// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:template_flutter/features/gamification/data/activity_table.drift.dart'
    as i1;
import 'package:template_flutter/features/gamification/data/activity_table.dart'
    as i2;
import 'package:template_flutter/core/database/database.dart' as i3;

typedef $$ActivitiesTableCreateCompanionBuilder =
    i1.ActivitiesCompanion Function({
      required String key,
      required String name,
      required int points,
      required String day,
      i0.Value<DateTime> createdAt,
      i0.Value<int> rowid,
    });
typedef $$ActivitiesTableUpdateCompanionBuilder =
    i1.ActivitiesCompanion Function({
      i0.Value<String> key,
      i0.Value<String> name,
      i0.Value<int> points,
      i0.Value<String> day,
      i0.Value<DateTime> createdAt,
      i0.Value<int> rowid,
    });

class $$ActivitiesTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$ActivitiesTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  i0.GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  i0.GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  i0.GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ActivitiesTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i1.$ActivitiesTable,
          i1.Activity,
          i1.$$ActivitiesTableFilterComposer,
          i1.$$ActivitiesTableOrderingComposer,
          i1.$$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (
            i1.Activity,
            i0.BaseReferences<
              i0.GeneratedDatabase,
              i1.$ActivitiesTable,
              i1.Activity
            >,
          ),
          i1.Activity,
          i0.PrefetchHooks Function()
        > {
  $$ActivitiesTableTableManager(
    i0.GeneratedDatabase db,
    i1.$ActivitiesTable table,
  ) : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              i1.$$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              i1.$$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              i1.$$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                i0.Value<String> key = const i0.Value.absent(),
                i0.Value<String> name = const i0.Value.absent(),
                i0.Value<int> points = const i0.Value.absent(),
                i0.Value<String> day = const i0.Value.absent(),
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.ActivitiesCompanion(
                key: key,
                name: name,
                points: points,
                day: day,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String name,
                required int points,
                required String day,
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.ActivitiesCompanion.insert(
                key: key,
                name: name,
                points: points,
                day: day,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<i1.$ActivitiesTable, i1.Activity>(table),
                  i0.BaseReferences<
                    i0.GeneratedDatabase,
                    i1.$ActivitiesTable,
                    i1.Activity
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i1.$ActivitiesTable,
      i1.Activity,
      i1.$$ActivitiesTableFilterComposer,
      i1.$$ActivitiesTableOrderingComposer,
      i1.$$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (
        i1.Activity,
        i0.BaseReferences<
          i0.GeneratedDatabase,
          i1.$ActivitiesTable,
          i1.Activity
        >,
      ),
      i1.Activity,
      i0.PrefetchHooks Function()
    >;
i0.Index get activitiesDay => i0.Index(
  'activities_day',
  'CREATE INDEX activities_day ON activities (day)',
);

class $ActivitiesTable extends i2.Activities
    with i0.TableInfo<$ActivitiesTable, i1.Activity> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _keyMeta = const i0.VerificationMeta('key');
  @override
  late final i0.GeneratedColumn<String> key = i0.GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _nameMeta = const i0.VerificationMeta(
    'name',
  );
  @override
  late final i0.GeneratedColumn<String> name = i0.GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _pointsMeta = const i0.VerificationMeta(
    'points',
  );
  @override
  late final i0.GeneratedColumn<int> points = i0.GeneratedColumn<int>(
    'points',
    aliasedName,
    false,
    type: i0.DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _dayMeta = const i0.VerificationMeta('day');
  @override
  late final i0.GeneratedColumn<String> day = i0.GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _createdAtMeta = const i0.VerificationMeta(
    'createdAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> createdAt =
      i0.GeneratedColumn<DateTime>(
        'created_at',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: i3.utcNow,
      );
  @override
  List<i0.GeneratedColumn> get $columns => [key, name, points, day, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.Activity> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {key};
  @override
  i1.Activity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.Activity(
      key: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      points: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.int,
        data['${effectivePrefix}points'],
      )!,
      day: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class Activity extends i0.DataClass implements i0.Insertable<i1.Activity> {
  /// The event and its `id`, such as `task_completed:42`. The same thing cannot
  /// count twice.
  final String key;
  final String name;
  final int points;

  /// The day of the user, such as `2026-05-01`. A streak is about days on the
  /// calendar, not about UTC.
  final String day;
  final DateTime createdAt;
  const Activity({
    required this.key,
    required this.name,
    required this.points,
    required this.day,
    required this.createdAt,
  });
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    map['key'] = i0.Variable<String>(key);
    map['name'] = i0.Variable<String>(name);
    map['points'] = i0.Variable<int>(points);
    map['day'] = i0.Variable<String>(day);
    map['created_at'] = i0.Variable<DateTime>(createdAt);
    return map;
  }

  i1.ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return i1.ActivitiesCompanion(
      key: i0.Value(key),
      name: i0.Value(name),
      points: i0.Value(points),
      day: i0.Value(day),
      createdAt: i0.Value(createdAt),
    );
  }

  factory Activity.fromJson(
    Map<String, dynamic> json, {
    i0.ValueSerializer? serializer,
  }) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return Activity(
      key: serializer.fromJson<String>(json['key']),
      name: serializer.fromJson<String>(json['name']),
      points: serializer.fromJson<int>(json['points']),
      day: serializer.fromJson<String>(json['day']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({i0.ValueSerializer? serializer}) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'name': serializer.toJson<String>(name),
      'points': serializer.toJson<int>(points),
      'day': serializer.toJson<String>(day),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  i1.Activity copyWith({
    String? key,
    String? name,
    int? points,
    String? day,
    DateTime? createdAt,
  }) => i1.Activity(
    key: key ?? this.key,
    name: name ?? this.name,
    points: points ?? this.points,
    day: day ?? this.day,
    createdAt: createdAt ?? this.createdAt,
  );
  Activity copyWithCompanion(i1.ActivitiesCompanion data) {
    return Activity(
      key: data.key.present ? data.key.value : this.key,
      name: data.name.present ? data.name.value : this.name,
      points: data.points.present ? data.points.value : this.points,
      day: data.day.present ? data.day.value : this.day,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Activity(')
          ..write('key: $key, ')
          ..write('name: $name, ')
          ..write('points: $points, ')
          ..write('day: $day, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, name, points, day, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is i1.Activity &&
          other.key == this.key &&
          other.name == this.name &&
          other.points == this.points &&
          other.day == this.day &&
          other.createdAt == this.createdAt);
}

class ActivitiesCompanion extends i0.UpdateCompanion<i1.Activity> {
  final i0.Value<String> key;
  final i0.Value<String> name;
  final i0.Value<int> points;
  final i0.Value<String> day;
  final i0.Value<DateTime> createdAt;
  final i0.Value<int> rowid;
  const ActivitiesCompanion({
    this.key = const i0.Value.absent(),
    this.name = const i0.Value.absent(),
    this.points = const i0.Value.absent(),
    this.day = const i0.Value.absent(),
    this.createdAt = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String key,
    required String name,
    required int points,
    required String day,
    this.createdAt = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  }) : key = i0.Value(key),
       name = i0.Value(name),
       points = i0.Value(points),
       day = i0.Value(day);
  static i0.Insertable<i1.Activity> custom({
    i0.Expression<String>? key,
    i0.Expression<String>? name,
    i0.Expression<int>? points,
    i0.Expression<String>? day,
    i0.Expression<DateTime>? createdAt,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (key != null) 'key': key,
      if (name != null) 'name': name,
      if (points != null) 'points': points,
      if (day != null) 'day': day,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i1.ActivitiesCompanion copyWith({
    i0.Value<String>? key,
    i0.Value<String>? name,
    i0.Value<int>? points,
    i0.Value<String>? day,
    i0.Value<DateTime>? createdAt,
    i0.Value<int>? rowid,
  }) {
    return i1.ActivitiesCompanion(
      key: key ?? this.key,
      name: name ?? this.name,
      points: points ?? this.points,
      day: day ?? this.day,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (key.present) {
      map['key'] = i0.Variable<String>(key.value);
    }
    if (name.present) {
      map['name'] = i0.Variable<String>(name.value);
    }
    if (points.present) {
      map['points'] = i0.Variable<int>(points.value);
    }
    if (day.present) {
      map['day'] = i0.Variable<String>(day.value);
    }
    if (createdAt.present) {
      map['created_at'] = i0.Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('key: $key, ')
          ..write('name: $name, ')
          ..write('points: $points, ')
          ..write('day: $day, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}
