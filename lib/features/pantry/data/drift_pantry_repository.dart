import 'package:drift/drift.dart';

import '../domain/pantry_item.dart';
import '../domain/pantry_repository.dart';
import 'pantry_database.dart';

class DriftPantryRepository implements PantryRepository {
  const DriftPantryRepository(this.database);
  final PantryDatabase database;

  @override
  Stream<PantryResult<List<PantryItem>>> watch() async* {
    try {
      final query = database.select(database.pantryItems)
        ..orderBy([
          (entry) => OrderingTerm.asc(entry.dateDay, nulls: NullsOrder.last),
          (entry) => OrderingTerm.asc(entry.id),
        ]);
      await for (final rows in query.watch()) {
        yield PantrySuccess(List.unmodifiable(rows.map(_toItem)));
      }
    } on Exception {
      yield const PantryFailure(PantryIssue.storage);
    }
  }

  @override
  Future<PantryResult<int>> add(PantryDraft draft) => _guard(() async {
    _validate(draft);
    return database.into(database.pantryItems).insert(_data(draft));
  });

  @override
  Future<PantryResult<void>> edit(PantryItem original, PantryDraft draft) =>
      _guard(() async {
        _validate(draft);
        await database.transaction(() async {
          final update = database.update(database.pantryItems)
            ..where(
              (row) =>
                  row.id.equals(original.id) &
                  row.revision.equals(original.revision),
            );
          final count = await update.write(
            _data(draft).copyWith(revision: Value(original.revision + 1)),
          );
          if (count == 0) {
            await _requireRow(original.id);
            throw const PantryException(PantryIssue.changed);
          }
        });
      });

  @override
  Future<PantryResult<int>> useOne(int id) => _guard(() async {
    return database.transaction(() async {
      final item = await _requireRow(id);
      final remaining = item.quantity - 1;
      if (remaining == 0) {
        await (database.delete(
          database.pantryItems,
        )..where((row) => row.id.equals(id))).go();
      } else {
        await (database.update(
          database.pantryItems,
        )..where((row) => row.id.equals(id))).write(
          PantryItemsCompanion(
            quantity: Value(remaining),
            revision: Value(item.revision + 1),
          ),
        );
      }
      return remaining;
    });
  });

  @override
  Future<PantryResult<void>> remove(PantryItem item) => _guard(() async {
    await database.transaction(() async {
      final delete = database.delete(database.pantryItems)
        ..where(
          (row) => row.id.equals(item.id) & row.revision.equals(item.revision),
        );
      if (await delete.go() == 0) {
        await _requireRow(item.id);
        throw const PantryException(PantryIssue.changed);
      }
    });
  });

  PantryItemsCompanion _data(PantryDraft draft) => PantryItemsCompanion.insert(
    name: draft.name.trim(),
    quantity: draft.quantity,
    location: Value(draft.location),
    dateDay: Value(draft.dateDay),
  );

  void _validate(PantryDraft draft) {
    if (!draft.isValid) throw const PantryException(PantryIssue.invalidInput);
  }

  Future<PantryRow> _requireRow(int id) async {
    final query = database.select(database.pantryItems)
      ..where((row) => row.id.equals(id));
    final item = await query.getSingleOrNull();
    if (item == null) throw const PantryException(PantryIssue.missing);
    return item;
  }

  PantryItem _toItem(PantryRow row) => PantryItem(
    id: row.id,
    name: row.name,
    quantity: row.quantity,
    location: row.location,
    dateDay: row.dateDay,
    revision: row.revision,
  );

  Future<PantryResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return PantrySuccess(await action());
    } on PantryException catch (error) {
      return PantryFailure(error.issue);
    } on Exception {
      return const PantryFailure(PantryIssue.storage);
    }
  }
}
