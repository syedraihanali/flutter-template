// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:template_flutter/features/tasks/data/tasks_table.drift.dart'
    as i1;
import 'package:template_flutter/features/tasks/model/task_priority.dart' as i2;
import 'package:template_flutter/core/notifications/app_notification.dart'
    as i3;
import 'package:template_flutter/features/tasks/data/tasks_table.dart' as i4;
import 'package:template_flutter/core/utils/id.dart' as i5;
import 'package:template_flutter/core/database/database.dart' as i6;
import 'package:drift/src/runtime/query_builder/query_builder.dart' as i7;

typedef $$TasksTableCreateCompanionBuilder = i1.TasksCompanion Function({
  i0.Value<String> id,
  i0.Value<DateTime> createdAt,
  i0.Value<DateTime> updatedAt,
  required String title,
  i0.Value<String> note,
  i0.Value<i2.TaskPriority> priority,
  i0.Value<DateTime?> dueAt,
  i0.Value<bool> hasReminder,
  i0.Value<i3.NotificationRepeat> repeat,
  i0.Value<DateTime?> doneAt,
  i0.Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = i1.TasksCompanion Function({
  i0.Value<String> id,
  i0.Value<DateTime> createdAt,
  i0.Value<DateTime> updatedAt,
  i0.Value<String> title,
  i0.Value<String> note,
  i0.Value<i2.TaskPriority> priority,
  i0.Value<DateTime?> dueAt,
  i0.Value<bool> hasReminder,
  i0.Value<i3.NotificationRepeat> repeat,
  i0.Value<DateTime?> doneAt,
  i0.Value<int> rowid,
});

class $$TasksTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnWithTypeConverterFilters<i2.TaskPriority, i2.TaskPriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => i0.ColumnWithTypeConverterFilters(column),
  );

  i0.ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<bool> get hasReminder => $composableBuilder(
    column: $table.hasReminder,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnWithTypeConverterFilters<
    i3.NotificationRepeat,
    i3.NotificationRepeat,
    String
  >
  get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => i0.ColumnWithTypeConverterFilters(column),
  );

  i0.ColumnFilters<DateTime> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<bool> get hasReminder => $composableBuilder(
    column: $table.hasReminder,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  i0.GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  i0.GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  i0.GeneratedColumnWithTypeConverter<i2.TaskPriority, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  i0.GeneratedColumn<bool> get hasReminder => $composableBuilder(
    column: $table.hasReminder,
    builder: (column) => column,
  );

  i0.GeneratedColumnWithTypeConverter<i3.NotificationRepeat, String>
  get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => column);
}

class $$TasksTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i1.$TasksTable,
          i1.Task,
          i1.$$TasksTableFilterComposer,
          i1.$$TasksTableOrderingComposer,
          i1.$$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (
            i1.Task,
            i0.BaseReferences<i0.GeneratedDatabase, i1.$TasksTable, i1.Task>,
          ),
          i1.Task,
          i0.PrefetchHooks Function()
        > {
  $$TasksTableTableManager(i0.GeneratedDatabase db, i1.$TasksTable table)
    : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              i1.$$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              i1.$$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              i1.$$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                i0.Value<String> id = const i0.Value.absent(),
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
                i0.Value<DateTime> updatedAt = const i0.Value.absent(),
                i0.Value<String> title = const i0.Value.absent(),
                i0.Value<String> note = const i0.Value.absent(),
                i0.Value<i2.TaskPriority> priority = const i0.Value.absent(),
                i0.Value<DateTime?> dueAt = const i0.Value.absent(),
                i0.Value<bool> hasReminder = const i0.Value.absent(),
                i0.Value<i3.NotificationRepeat> repeat =
                    const i0.Value.absent(),
                i0.Value<DateTime?> doneAt = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.TasksCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                note: note,
                priority: priority,
                dueAt: dueAt,
                hasReminder: hasReminder,
                repeat: repeat,
                doneAt: doneAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                i0.Value<String> id = const i0.Value.absent(),
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
                i0.Value<DateTime> updatedAt = const i0.Value.absent(),
                required String title,
                i0.Value<String> note = const i0.Value.absent(),
                i0.Value<i2.TaskPriority> priority = const i0.Value.absent(),
                i0.Value<DateTime?> dueAt = const i0.Value.absent(),
                i0.Value<bool> hasReminder = const i0.Value.absent(),
                i0.Value<i3.NotificationRepeat> repeat =
                    const i0.Value.absent(),
                i0.Value<DateTime?> doneAt = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.TasksCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                note: note,
                priority: priority,
                dueAt: dueAt,
                hasReminder: hasReminder,
                repeat: repeat,
                doneAt: doneAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<i1.$TasksTable, i1.Task>(table),
                  i0.BaseReferences<
                    i0.GeneratedDatabase,
                    i1.$TasksTable,
                    i1.Task
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i1.$TasksTable,
      i1.Task,
      i1.$$TasksTableFilterComposer,
      i1.$$TasksTableOrderingComposer,
      i1.$$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (
        i1.Task,
        i0.BaseReferences<i0.GeneratedDatabase, i1.$TasksTable, i1.Task>,
      ),
      i1.Task,
      i0.PrefetchHooks Function()
    >;
i0.Index get tasksDue =>
    i0.Index('tasks_due', 'CREATE INDEX tasks_due ON tasks (due_at)');

class $TasksTable extends i4.Tasks with i0.TableInfo<$TasksTable, i1.Task> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _idMeta = const i0.VerificationMeta('id');
  @override
  late final i0.GeneratedColumn<String> id = i0.GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: i5.Id.create,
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
        clientDefault: i6.utcNow,
      );
  static const i0.VerificationMeta _updatedAtMeta = const i0.VerificationMeta(
    'updatedAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> updatedAt =
      i0.GeneratedColumn<DateTime>(
        'updated_at',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: i6.utcNow,
      );
  static const i0.VerificationMeta _titleMeta = const i0.VerificationMeta(
    'title',
  );
  @override
  late final i0.GeneratedColumn<String> title = i0.GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _noteMeta = const i0.VerificationMeta(
    'note',
  );
  @override
  late final i0.GeneratedColumn<String> note = i0.GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const i7.Constant(''),
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i2.TaskPriority, String>
  priority = i0.GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const i7.Constant('normal'),
  ).withConverter<i2.TaskPriority>(i1.$TasksTable.$converterpriority);
  static const i0.VerificationMeta _dueAtMeta = const i0.VerificationMeta(
    'dueAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> dueAt = i0.GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: i0.DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _hasReminderMeta = const i0.VerificationMeta(
    'hasReminder',
  );
  @override
  late final i0.GeneratedColumn<bool> hasReminder = i0.GeneratedColumn<bool>(
    'has_reminder',
    aliasedName,
    false,
    type: i0.DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'CHECK ("has_reminder" IN (0, 1))',
    ),
    defaultValue: const i7.Constant(false),
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i3.NotificationRepeat, String>
  repeat = i0.GeneratedColumn<String>(
    'repeat',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const i7.Constant('never'),
  ).withConverter<i3.NotificationRepeat>(i1.$TasksTable.$converterrepeat);
  static const i0.VerificationMeta _doneAtMeta = const i0.VerificationMeta(
    'doneAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> doneAt = i0.GeneratedColumn<DateTime>(
    'done_at',
    aliasedName,
    true,
    type: i0.DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<i0.GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    title,
    note,
    priority,
    dueAt,
    hasReminder,
    repeat,
    doneAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.Task> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('has_reminder')) {
      context.handle(
        _hasReminderMeta,
        hasReminder.isAcceptableOrUnknown(
          data['has_reminder']!,
          _hasReminderMeta,
        ),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
      );
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {id};
  @override
  i1.Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.Task(
      id: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      title: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      note: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      priority: i1.$TasksTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}priority'],
        )!,
      ),
      dueAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      hasReminder: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.bool,
        data['${effectivePrefix}has_reminder'],
      )!,
      repeat: i1.$TasksTable.$converterrepeat.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}repeat'],
        )!,
      ),
      doneAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}done_at'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static i0.JsonTypeConverter2<i2.TaskPriority, String, String>
  $converterpriority = const i0.EnumNameConverter<i2.TaskPriority>(
    i2.TaskPriority.values,
  );
  static i0.JsonTypeConverter2<i3.NotificationRepeat, String, String>
  $converterrepeat = const i0.EnumNameConverter<i3.NotificationRepeat>(
    i3.NotificationRepeat.values,
  );
}

class Task extends i0.DataClass implements i0.Insertable<i1.Task> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String title;
  final String note;
  final i2.TaskPriority priority;
  final DateTime? dueAt;

  /// Whether the phone reminds the user at [dueAt].
  final bool hasReminder;
  final i3.NotificationRepeat repeat;

  /// Null means it is open.
  final DateTime? doneAt;
  const Task({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    required this.note,
    required this.priority,
    this.dueAt,
    required this.hasReminder,
    required this.repeat,
    this.doneAt,
  });
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    map['id'] = i0.Variable<String>(id);
    map['created_at'] = i0.Variable<DateTime>(createdAt);
    map['updated_at'] = i0.Variable<DateTime>(updatedAt);
    map['title'] = i0.Variable<String>(title);
    map['note'] = i0.Variable<String>(note);
    {
      map['priority'] = i0.Variable<String>(
        i1.$TasksTable.$converterpriority.toSql(priority),
      );
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = i0.Variable<DateTime>(dueAt);
    }
    map['has_reminder'] = i0.Variable<bool>(hasReminder);
    {
      map['repeat'] = i0.Variable<String>(
        i1.$TasksTable.$converterrepeat.toSql(repeat),
      );
    }
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = i0.Variable<DateTime>(doneAt);
    }
    return map;
  }

  i1.TasksCompanion toCompanion(bool nullToAbsent) {
    return i1.TasksCompanion(
      id: i0.Value(id),
      createdAt: i0.Value(createdAt),
      updatedAt: i0.Value(updatedAt),
      title: i0.Value(title),
      note: i0.Value(note),
      priority: i0.Value(priority),
      dueAt: dueAt == null && nullToAbsent
          ? const i0.Value.absent()
          : i0.Value(dueAt),
      hasReminder: i0.Value(hasReminder),
      repeat: i0.Value(repeat),
      doneAt: doneAt == null && nullToAbsent
          ? const i0.Value.absent()
          : i0.Value(doneAt),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    i0.ValueSerializer? serializer,
  }) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      title: serializer.fromJson<String>(json['title']),
      note: serializer.fromJson<String>(json['note']),
      priority: i1.$TasksTable.$converterpriority.fromJson(
        serializer.fromJson<String>(json['priority']),
      ),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      hasReminder: serializer.fromJson<bool>(json['hasReminder']),
      repeat: i1.$TasksTable.$converterrepeat.fromJson(
        serializer.fromJson<String>(json['repeat']),
      ),
      doneAt: serializer.fromJson<DateTime?>(json['doneAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({i0.ValueSerializer? serializer}) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'title': serializer.toJson<String>(title),
      'note': serializer.toJson<String>(note),
      'priority': serializer.toJson<String>(
        i1.$TasksTable.$converterpriority.toJson(priority),
      ),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'hasReminder': serializer.toJson<bool>(hasReminder),
      'repeat': serializer.toJson<String>(
        i1.$TasksTable.$converterrepeat.toJson(repeat),
      ),
      'doneAt': serializer.toJson<DateTime?>(doneAt),
    };
  }

  i1.Task copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? title,
    String? note,
    i2.TaskPriority? priority,
    i0.Value<DateTime?> dueAt = const i0.Value.absent(),
    bool? hasReminder,
    i3.NotificationRepeat? repeat,
    i0.Value<DateTime?> doneAt = const i0.Value.absent(),
  }) => i1.Task(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    title: title ?? this.title,
    note: note ?? this.note,
    priority: priority ?? this.priority,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    hasReminder: hasReminder ?? this.hasReminder,
    repeat: repeat ?? this.repeat,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
  );
  Task copyWithCompanion(i1.TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      title: data.title.present ? data.title.value : this.title,
      note: data.note.present ? data.note.value : this.note,
      priority: data.priority.present ? data.priority.value : this.priority,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      hasReminder: data.hasReminder.present
          ? data.hasReminder.value
          : this.hasReminder,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('priority: $priority, ')
          ..write('dueAt: $dueAt, ')
          ..write('hasReminder: $hasReminder, ')
          ..write('repeat: $repeat, ')
          ..write('doneAt: $doneAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    title,
    note,
    priority,
    dueAt,
    hasReminder,
    repeat,
    doneAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is i1.Task &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.title == this.title &&
          other.note == this.note &&
          other.priority == this.priority &&
          other.dueAt == this.dueAt &&
          other.hasReminder == this.hasReminder &&
          other.repeat == this.repeat &&
          other.doneAt == this.doneAt);
}

class TasksCompanion extends i0.UpdateCompanion<i1.Task> {
  final i0.Value<String> id;
  final i0.Value<DateTime> createdAt;
  final i0.Value<DateTime> updatedAt;
  final i0.Value<String> title;
  final i0.Value<String> note;
  final i0.Value<i2.TaskPriority> priority;
  final i0.Value<DateTime?> dueAt;
  final i0.Value<bool> hasReminder;
  final i0.Value<i3.NotificationRepeat> repeat;
  final i0.Value<DateTime?> doneAt;
  final i0.Value<int> rowid;
  const TasksCompanion({
    this.id = const i0.Value.absent(),
    this.createdAt = const i0.Value.absent(),
    this.updatedAt = const i0.Value.absent(),
    this.title = const i0.Value.absent(),
    this.note = const i0.Value.absent(),
    this.priority = const i0.Value.absent(),
    this.dueAt = const i0.Value.absent(),
    this.hasReminder = const i0.Value.absent(),
    this.repeat = const i0.Value.absent(),
    this.doneAt = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  TasksCompanion.insert({
    this.id = const i0.Value.absent(),
    this.createdAt = const i0.Value.absent(),
    this.updatedAt = const i0.Value.absent(),
    required String title,
    this.note = const i0.Value.absent(),
    this.priority = const i0.Value.absent(),
    this.dueAt = const i0.Value.absent(),
    this.hasReminder = const i0.Value.absent(),
    this.repeat = const i0.Value.absent(),
    this.doneAt = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  }) : title = i0.Value(title);
  static i0.Insertable<i1.Task> custom({
    i0.Expression<String>? id,
    i0.Expression<DateTime>? createdAt,
    i0.Expression<DateTime>? updatedAt,
    i0.Expression<String>? title,
    i0.Expression<String>? note,
    i0.Expression<String>? priority,
    i0.Expression<DateTime>? dueAt,
    i0.Expression<bool>? hasReminder,
    i0.Expression<String>? repeat,
    i0.Expression<DateTime>? doneAt,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (title != null) 'title': title,
      if (note != null) 'note': note,
      if (priority != null) 'priority': priority,
      if (dueAt != null) 'due_at': dueAt,
      if (hasReminder != null) 'has_reminder': hasReminder,
      if (repeat != null) 'repeat': repeat,
      if (doneAt != null) 'done_at': doneAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i1.TasksCompanion copyWith({
    i0.Value<String>? id,
    i0.Value<DateTime>? createdAt,
    i0.Value<DateTime>? updatedAt,
    i0.Value<String>? title,
    i0.Value<String>? note,
    i0.Value<i2.TaskPriority>? priority,
    i0.Value<DateTime?>? dueAt,
    i0.Value<bool>? hasReminder,
    i0.Value<i3.NotificationRepeat>? repeat,
    i0.Value<DateTime?>? doneAt,
    i0.Value<int>? rowid,
  }) {
    return i1.TasksCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      title: title ?? this.title,
      note: note ?? this.note,
      priority: priority ?? this.priority,
      dueAt: dueAt ?? this.dueAt,
      hasReminder: hasReminder ?? this.hasReminder,
      repeat: repeat ?? this.repeat,
      doneAt: doneAt ?? this.doneAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (id.present) {
      map['id'] = i0.Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = i0.Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = i0.Variable<DateTime>(updatedAt.value);
    }
    if (title.present) {
      map['title'] = i0.Variable<String>(title.value);
    }
    if (note.present) {
      map['note'] = i0.Variable<String>(note.value);
    }
    if (priority.present) {
      map['priority'] = i0.Variable<String>(
        i1.$TasksTable.$converterpriority.toSql(priority.value),
      );
    }
    if (dueAt.present) {
      map['due_at'] = i0.Variable<DateTime>(dueAt.value);
    }
    if (hasReminder.present) {
      map['has_reminder'] = i0.Variable<bool>(hasReminder.value);
    }
    if (repeat.present) {
      map['repeat'] = i0.Variable<String>(
        i1.$TasksTable.$converterrepeat.toSql(repeat.value),
      );
    }
    if (doneAt.present) {
      map['done_at'] = i0.Variable<DateTime>(doneAt.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('priority: $priority, ')
          ..write('dueAt: $dueAt, ')
          ..write('hasReminder: $hasReminder, ')
          ..write('repeat: $repeat, ')
          ..write('doneAt: $doneAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}
