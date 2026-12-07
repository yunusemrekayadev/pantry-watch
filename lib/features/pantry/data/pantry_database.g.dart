// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pantry_database.dart';

// ignore_for_file: type=lint
class $PantryItemsTable extends PantryItems
    with TableInfo<$PantryItemsTable, PantryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PantryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>(
      'quantity BETWEEN 1 AND ${PantryDraft.maxQuantity}',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateDayMeta = const VerificationMeta(
    'dateDay',
  );
  @override
  late final GeneratedColumn<int> dateDay = GeneratedColumn<int>(
    'date_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StorageLocation, String>
  location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pantry'),
  ).withConverter<StorageLocation>($PantryItemsTable.$converterlocation);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    quantity,
    dateDay,
    location,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pantry_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PantryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('date_day')) {
      context.handle(
        _dateDayMeta,
        dateDay.isAcceptableOrUnknown(data['date_day']!, _dateDayMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PantryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PantryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      dateDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_day'],
      ),
      location: $PantryItemsTable.$converterlocation.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}location'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $PantryItemsTable createAlias(String alias) {
    return $PantryItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StorageLocation, String, String>
  $converterlocation = const EnumNameConverter<StorageLocation>(
    StorageLocation.values,
  );
}

class PantryRow extends DataClass implements Insertable<PantryRow> {
  final int id;
  final String name;
  final int quantity;
  final int? dateDay;
  final StorageLocation location;
  final int revision;
  const PantryRow({
    required this.id,
    required this.name,
    required this.quantity,
    this.dateDay,
    required this.location,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || dateDay != null) {
      map['date_day'] = Variable<int>(dateDay);
    }
    {
      map['location'] = Variable<String>(
        $PantryItemsTable.$converterlocation.toSql(location),
      );
    }
    map['revision'] = Variable<int>(revision);
    return map;
  }

  PantryItemsCompanion toCompanion(bool nullToAbsent) {
    return PantryItemsCompanion(
      id: Value(id),
      name: Value(name),
      quantity: Value(quantity),
      dateDay: dateDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dateDay),
      location: Value(location),
      revision: Value(revision),
    );
  }

  factory PantryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PantryRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<int>(json['quantity']),
      dateDay: serializer.fromJson<int?>(json['dateDay']),
      location: $PantryItemsTable.$converterlocation.fromJson(
        serializer.fromJson<String>(json['location']),
      ),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<int>(quantity),
      'dateDay': serializer.toJson<int?>(dateDay),
      'location': serializer.toJson<String>(
        $PantryItemsTable.$converterlocation.toJson(location),
      ),
      'revision': serializer.toJson<int>(revision),
    };
  }

  PantryRow copyWith({
    int? id,
    String? name,
    int? quantity,
    Value<int?> dateDay = const Value.absent(),
    StorageLocation? location,
    int? revision,
  }) => PantryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    dateDay: dateDay.present ? dateDay.value : this.dateDay,
    location: location ?? this.location,
    revision: revision ?? this.revision,
  );
  PantryRow copyWithCompanion(PantryItemsCompanion data) {
    return PantryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      dateDay: data.dateDay.present ? data.dateDay.value : this.dateDay,
      location: data.location.present ? data.location.value : this.location,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PantryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('dateDay: $dateDay, ')
          ..write('location: $location, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, quantity, dateDay, location, revision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PantryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.dateDay == this.dateDay &&
          other.location == this.location &&
          other.revision == this.revision);
}

class PantryItemsCompanion extends UpdateCompanion<PantryRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> quantity;
  final Value<int?> dateDay;
  final Value<StorageLocation> location;
  final Value<int> revision;
  const PantryItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.dateDay = const Value.absent(),
    this.location = const Value.absent(),
    this.revision = const Value.absent(),
  });
  PantryItemsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int quantity,
    this.dateDay = const Value.absent(),
    this.location = const Value.absent(),
    this.revision = const Value.absent(),
  }) : name = Value(name),
       quantity = Value(quantity);
  static Insertable<PantryRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? quantity,
    Expression<int>? dateDay,
    Expression<String>? location,
    Expression<int>? revision,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (dateDay != null) 'date_day': dateDay,
      if (location != null) 'location': location,
      if (revision != null) 'revision': revision,
    });
  }

  PantryItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? quantity,
    Value<int?>? dateDay,
    Value<StorageLocation>? location,
    Value<int>? revision,
  }) {
    return PantryItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      dateDay: dateDay ?? this.dateDay,
      location: location ?? this.location,
      revision: revision ?? this.revision,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (dateDay.present) {
      map['date_day'] = Variable<int>(dateDay.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(
        $PantryItemsTable.$converterlocation.toSql(location.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PantryItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('dateDay: $dateDay, ')
          ..write('location: $location, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }
}

abstract class _$PantryDatabase extends GeneratedDatabase {
  _$PantryDatabase(QueryExecutor e) : super(e);
  $PantryDatabaseManager get managers => $PantryDatabaseManager(this);
  late final $PantryItemsTable pantryItems = $PantryItemsTable(this);
  late final Index pantryItemsDate = Index(
    'pantry_items_date',
    'CREATE INDEX pantry_items_date ON pantry_items (date_day, id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    pantryItems,
    pantryItemsDate,
  ];
}

typedef $$PantryItemsTableCreateCompanionBuilder =
    PantryItemsCompanion Function({
      Value<int> id,
      required String name,
      required int quantity,
      Value<int?> dateDay,
      Value<StorageLocation> location,
      Value<int> revision,
    });
typedef $$PantryItemsTableUpdateCompanionBuilder =
    PantryItemsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> quantity,
      Value<int?> dateDay,
      Value<StorageLocation> location,
      Value<int> revision,
    });

class $$PantryItemsTableFilterComposer
    extends Composer<_$PantryDatabase, $PantryItemsTable> {
  $$PantryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dateDay => $composableBuilder(
    column: $table.dateDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StorageLocation, StorageLocation, String>
  get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PantryItemsTableOrderingComposer
    extends Composer<_$PantryDatabase, $PantryItemsTable> {
  $$PantryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dateDay => $composableBuilder(
    column: $table.dateDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PantryItemsTableAnnotationComposer
    extends Composer<_$PantryDatabase, $PantryItemsTable> {
  $$PantryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get dateDay =>
      $composableBuilder(column: $table.dateDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StorageLocation, String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);
}

class $$PantryItemsTableTableManager
    extends
        RootTableManager<
          _$PantryDatabase,
          $PantryItemsTable,
          PantryRow,
          $$PantryItemsTableFilterComposer,
          $$PantryItemsTableOrderingComposer,
          $$PantryItemsTableAnnotationComposer,
          $$PantryItemsTableCreateCompanionBuilder,
          $$PantryItemsTableUpdateCompanionBuilder,
          (
            PantryRow,
            BaseReferences<_$PantryDatabase, $PantryItemsTable, PantryRow>,
          ),
          PantryRow,
          PrefetchHooks Function()
        > {
  $$PantryItemsTableTableManager(_$PantryDatabase db, $PantryItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PantryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PantryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PantryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int?> dateDay = const Value.absent(),
                Value<StorageLocation> location = const Value.absent(),
                Value<int> revision = const Value.absent(),
              }) => PantryItemsCompanion(
                id: id,
                name: name,
                quantity: quantity,
                dateDay: dateDay,
                location: location,
                revision: revision,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int quantity,
                Value<int?> dateDay = const Value.absent(),
                Value<StorageLocation> location = const Value.absent(),
                Value<int> revision = const Value.absent(),
              }) => PantryItemsCompanion.insert(
                id: id,
                name: name,
                quantity: quantity,
                dateDay: dateDay,
                location: location,
                revision: revision,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PantryItemsTable, PantryRow>(table),
                  BaseReferences<
                    _$PantryDatabase,
                    $PantryItemsTable,
                    PantryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PantryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$PantryDatabase,
      $PantryItemsTable,
      PantryRow,
      $$PantryItemsTableFilterComposer,
      $$PantryItemsTableOrderingComposer,
      $$PantryItemsTableAnnotationComposer,
      $$PantryItemsTableCreateCompanionBuilder,
      $$PantryItemsTableUpdateCompanionBuilder,
      (
        PantryRow,
        BaseReferences<_$PantryDatabase, $PantryItemsTable, PantryRow>,
      ),
      PantryRow,
      PrefetchHooks Function()
    >;

class $PantryDatabaseManager {
  final _$PantryDatabase _db;
  $PantryDatabaseManager(this._db);
  $$PantryItemsTableTableManager get pantryItems =>
      $$PantryItemsTableTableManager(_db, _db.pantryItems);
}
