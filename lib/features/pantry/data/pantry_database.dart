import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../domain/pantry_item.dart';

part 'pantry_database.g.dart';

@DataClassName('PantryRow')
@TableIndex(name: 'pantry_items_date', columns: {#dateDay, #id})
class PantryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get quantity => integer().check(
    const CustomExpression<bool>(
      'quantity BETWEEN 1 AND ${PantryDraft.maxQuantity}',
    ),
  )();
  IntColumn get dateDay => integer().nullable()();
  TextColumn get location =>
      textEnum<StorageLocation>().withDefault(const Constant('pantry'))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
}

@DriftDatabase(tables: [PantryItems])
class PantryDatabase extends _$PantryDatabase {
  PantryDatabase(super.executor);

  factory PantryDatabase.local() => PantryDatabase(
    LazyDatabase(() async {
      final directory = await getApplicationSupportDirectory();
      await directory.create(recursive: true);
      return NativeDatabase.createInBackground(
        File(path.join(directory.path, 'pantry.sqlite')),
      );
    }),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from != 1 || to != 2) {
        throw UnsupportedError('Unsupported pantry schema upgrade.');
      }
      await transaction(() async {
        await migrator.addColumn(pantryItems, pantryItems.location);
        await migrator.addColumn(pantryItems, pantryItems.revision);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS pantry_items_date ON pantry_items (date_day, id)',
        );
      });
    },
  );
}
