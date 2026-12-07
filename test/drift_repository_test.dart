import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_watch/features/pantry/data/drift_pantry_repository.dart';
import 'package:pantry_watch/features/pantry/data/pantry_database.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_item.dart';
import 'package:pantry_watch/features/pantry/domain/pantry_repository.dart';
import 'package:path/path.dart' as path;

PantryDraft draft(String name, {int quantity = 2, int? day}) => PantryDraft(
  name: name,
  quantity: quantity,
  dateDay: day,
  location: StorageLocation.fridge,
);

Future<List<PantryItem>> firstSnapshot(
  DriftPantryRepository repository,
) async =>
    (await repository.watch().first as PantrySuccess<List<PantryItem>>).value;

void main() {
  late PantryDatabase db;
  late DriftPantryRepository repo;

  void startRepository() {
    db = PantryDatabase(NativeDatabase.memory());
    repo = DriftPantryRepository(db);
    addTearDown(db.close);
  }

  test(
    'stream emits changes and sorts dated items before undated items',
    () async {
      startRepository();
      final events = StreamIterator(repo.watch());
      addTearDown(events.cancel);
      expect(await events.moveNext(), isTrue);
      expect(
        (events.current as PantrySuccess<List<PantryItem>>).value,
        isEmpty,
      );
      await repo.add(draft('Rice'));
      expect(await events.moveNext(), isTrue);
      expect(
        (events.current as PantrySuccess<List<PantryItem>>).value.single.name,
        'Rice',
      );
      await repo.add(draft('  Oats  ', day: 26000));
      await repo.add(draft('Yogurt', day: 25000));
      expect((await firstSnapshot(repo)).map((item) => item.name), [
        'Yogurt',
        'Oats',
        'Rice',
      ]);
    },
  );

  test(
    'atomic decrements leave no zero rows and stale edits stay rejected',
    () async {
      startRepository();
      final id = (await repo.add(draft('Peas')) as PantrySuccess<int>).value;
      final previous = (await firstSnapshot(repo)).single;
      expect((await repo.useOne(id) as PantrySuccess<int>).value, 1);
      expect(
        (await repo.edit(
          previous,
          draft('Peas', quantity: 9),
        ) as PantryFailure<void>).issue,
        PantryIssue.changed,
      );
      expect(
        (await repo.remove(previous) as PantryFailure<void>).issue,
        PantryIssue.changed,
      );
      expect((await repo.useOne(id) as PantrySuccess<int>).value, 0);
      expect(
        (await repo.useOne(id) as PantryFailure<int>).issue,
        PantryIssue.missing,
      );
      expect(
        (await repo.edit(previous, draft('Peas')) as PantryFailure<void>).issue,
        PantryIssue.missing,
      );
      expect(await firstSnapshot(repo), isEmpty);
    },
  );

  test(
    'serializes two concurrent uses and preserves successful edits',
    () async {
      startRepository();
      final id = (await repo.add(
        draft('Beans', quantity: 3),
      ) as PantrySuccess<int>).value;
      final outcomes = await Future.wait([repo.useOne(id), repo.useOne(id)]);
      expect(
        outcomes.map((event) => (event as PantrySuccess<int>).value),
        unorderedEquals([2, 1]),
      );
      final current = (await firstSnapshot(repo)).single;
      expect(
        await repo.edit(current, draft('White beans', day: 21000)),
        isA<PantrySuccess<void>>(),
      );
      final updated = (await firstSnapshot(repo)).single;
      expect(updated.name, 'White beans');
      expect(updated.dateDay, 21000);
      expect(updated.revision, current.revision + 1);
      expect(await repo.remove(updated), isA<PantrySuccess<void>>());
      expect(await firstSnapshot(repo), isEmpty);
    },
  );

  test('rejects bad input and enforces quantity in SQLite', () async {
    startRepository();
    expect(
      (await repo.add(draft('Oats', quantity: 0)) as PantryFailure<int>).issue,
      PantryIssue.invalidInput,
    );
    await expectLater(
      db.customStatement(
        'INSERT INTO pantry_items (name, quantity) VALUES (?, ?)',
        ['Oats', 0],
      ),
      throwsException,
    );
    expect(await firstSnapshot(repo), isEmpty);
  });

  test(
    'upgrades a real v1 file, preserves stock, and keeps ID allocation',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'pantry-upgrade-',
      );
      final file = File(path.join(directory.path, 'pantry.sqlite'));
      final sql = await File('test/fixtures/schema_v1.sql').readAsString();
      final migrated = PantryDatabase(
        NativeDatabase(
          file,
          setup: (raw) {
            raw.execute(sql);
            raw.execute(
              "INSERT INTO pantry_items (id, name, quantity, date_day) VALUES (7, 'Dried lentils', 4, 21001), (13, 'Rice', 2, NULL)",
            );
          },
        ),
      );
      addTearDown(() async {
        await migrated.close();
        await directory.delete(recursive: true);
      });
      final upgraded = DriftPantryRepository(migrated);
      final items = await firstSnapshot(upgraded);
      expect(items.map((item) => item.id), [7, 13]);
      expect(items.first.name, 'Dried lentils');
      expect(items.first.quantity, 4);
      expect(items.first.dateDay, 21001);
      expect(items.last.dateDay, isNull);
      expect(
        items.every(
          (item) =>
              item.location == StorageLocation.pantry && item.revision == 0,
        ),
        isTrue,
      );
      expect(
        (await migrated.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        2,
      );
      final indexes = await migrated
          .customSelect('PRAGMA index_list(pantry_items)')
          .get();
      expect(
        indexes.map((row) => row.read<String>('name')),
        contains('pantry_items_date'),
      );
      expect(
        (await upgraded.add(draft('Chickpeas')) as PantrySuccess<int>).value,
        greaterThan(13),
      );
      expect(
        await upgraded.edit(items.first, draft('Lentils', quantity: 3)),
        isA<PantrySuccess<void>>(),
      );
    },
  );
}
