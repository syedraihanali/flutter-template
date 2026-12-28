// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:template_flutter/core/database/core_tables.drift.dart' as i1;
import 'package:template_flutter/core/database/core_tables.dart' as i2;
import 'package:template_flutter/core/network/json.dart' as i3;
import 'package:drift/src/runtime/query_builder/query_builder.dart' as i4;
import 'package:template_flutter/core/database/database.dart' as i5;

typedef $$OutboxEntriesTableCreateCompanionBuilder =
    i1.OutboxEntriesCompanion Function({
      i0.Value<int> position,
      required String id,
      required String collection,
      required String recordId,
      required i2.OutboxAction action,
      required i3.Json body,
      i0.Value<int> attempts,
      i0.Value<String?> error,
      i0.Value<bool> isRefused,
      i0.Value<DateTime> createdAt,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    i1.OutboxEntriesCompanion Function({
      i0.Value<int> position,
      i0.Value<String> id,
      i0.Value<String> collection,
      i0.Value<String> recordId,
      i0.Value<i2.OutboxAction> action,
      i0.Value<i3.Json> body,
      i0.Value<int> attempts,
      i0.Value<String?> error,
      i0.Value<bool> isRefused,
      i0.Value<DateTime> createdAt,
    });

class $$OutboxEntriesTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnWithTypeConverterFilters<i2.OutboxAction, i2.OutboxAction, String>
  get action => $composableBuilder(
    column: $table.action,
    builder: (column) => i0.ColumnWithTypeConverterFilters(column),
  );

  i0.ColumnWithTypeConverterFilters<i3.Json, i3.Json, String> get body =>
      $composableBuilder(
        column: $table.body,
        builder: (column) => i0.ColumnWithTypeConverterFilters(column),
      );

  i0.ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<bool> get isRefused => $composableBuilder(
    column: $table.isRefused,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<bool> get isRefused => $composableBuilder(
    column: $table.isRefused,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  i0.GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  i0.GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  i0.GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  i0.GeneratedColumnWithTypeConverter<i2.OutboxAction, String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  i0.GeneratedColumnWithTypeConverter<i3.Json, String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  i0.GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  i0.GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  i0.GeneratedColumn<bool> get isRefused =>
      $composableBuilder(column: $table.isRefused, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxEntriesTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i1.$OutboxEntriesTable,
          i1.OutboxEntry,
          i1.$$OutboxEntriesTableFilterComposer,
          i1.$$OutboxEntriesTableOrderingComposer,
          i1.$$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            i1.OutboxEntry,
            i0.BaseReferences<
              i0.GeneratedDatabase,
              i1.$OutboxEntriesTable,
              i1.OutboxEntry
            >,
          ),
          i1.OutboxEntry,
          i0.PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(
    i0.GeneratedDatabase db,
    i1.$OutboxEntriesTable table,
  ) : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              i1.$$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              i1.$$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              i1.$$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                i0.Value<int> position = const i0.Value.absent(),
                i0.Value<String> id = const i0.Value.absent(),
                i0.Value<String> collection = const i0.Value.absent(),
                i0.Value<String> recordId = const i0.Value.absent(),
                i0.Value<i2.OutboxAction> action = const i0.Value.absent(),
                i0.Value<i3.Json> body = const i0.Value.absent(),
                i0.Value<int> attempts = const i0.Value.absent(),
                i0.Value<String?> error = const i0.Value.absent(),
                i0.Value<bool> isRefused = const i0.Value.absent(),
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
              }) => i1.OutboxEntriesCompanion(
                position: position,
                id: id,
                collection: collection,
                recordId: recordId,
                action: action,
                body: body,
                attempts: attempts,
                error: error,
                isRefused: isRefused,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                i0.Value<int> position = const i0.Value.absent(),
                required String id,
                required String collection,
                required String recordId,
                required i2.OutboxAction action,
                required i3.Json body,
                i0.Value<int> attempts = const i0.Value.absent(),
                i0.Value<String?> error = const i0.Value.absent(),
                i0.Value<bool> isRefused = const i0.Value.absent(),
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
              }) => i1.OutboxEntriesCompanion.insert(
                position: position,
                id: id,
                collection: collection,
                recordId: recordId,
                action: action,
                body: body,
                attempts: attempts,
                error: error,
                isRefused: isRefused,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<i1.$OutboxEntriesTable, i1.OutboxEntry>(table),
                  i0.BaseReferences<
                    i0.GeneratedDatabase,
                    i1.$OutboxEntriesTable,
                    i1.OutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i1.$OutboxEntriesTable,
      i1.OutboxEntry,
      i1.$$OutboxEntriesTableFilterComposer,
      i1.$$OutboxEntriesTableOrderingComposer,
      i1.$$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        i1.OutboxEntry,
        i0.BaseReferences<
          i0.GeneratedDatabase,
          i1.$OutboxEntriesTable,
          i1.OutboxEntry
        >,
      ),
      i1.OutboxEntry,
      i0.PrefetchHooks Function()
    >;
typedef $$SyncCursorsTableCreateCompanionBuilder =
    i1.SyncCursorsCompanion Function({
      required String collection,
      i0.Value<String?> cursor,
      required DateTime syncedAt,
      i0.Value<int> rowid,
    });
typedef $$SyncCursorsTableUpdateCompanionBuilder =
    i1.SyncCursorsCompanion Function({
      i0.Value<String> collection,
      i0.Value<String?> cursor,
      i0.Value<DateTime> syncedAt,
      i0.Value<int> rowid,
    });

class $$SyncCursorsTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$SyncCursorsTable> {
  $$SyncCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$SyncCursorsTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$SyncCursorsTable> {
  $$SyncCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$SyncCursorsTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$SyncCursorsTable> {
  $$SyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  i0.GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$SyncCursorsTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i1.$SyncCursorsTable,
          i1.SyncCursor,
          i1.$$SyncCursorsTableFilterComposer,
          i1.$$SyncCursorsTableOrderingComposer,
          i1.$$SyncCursorsTableAnnotationComposer,
          $$SyncCursorsTableCreateCompanionBuilder,
          $$SyncCursorsTableUpdateCompanionBuilder,
          (
            i1.SyncCursor,
            i0.BaseReferences<
              i0.GeneratedDatabase,
              i1.$SyncCursorsTable,
              i1.SyncCursor
            >,
          ),
          i1.SyncCursor,
          i0.PrefetchHooks Function()
        > {
  $$SyncCursorsTableTableManager(
    i0.GeneratedDatabase db,
    i1.$SyncCursorsTable table,
  ) : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              i1.$$SyncCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              i1.$$SyncCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              i1.$$SyncCursorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                i0.Value<String> collection = const i0.Value.absent(),
                i0.Value<String?> cursor = const i0.Value.absent(),
                i0.Value<DateTime> syncedAt = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.SyncCursorsCompanion(
                collection: collection,
                cursor: cursor,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                i0.Value<String?> cursor = const i0.Value.absent(),
                required DateTime syncedAt,
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.SyncCursorsCompanion.insert(
                collection: collection,
                cursor: cursor,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<i1.$SyncCursorsTable, i1.SyncCursor>(table),
                  i0.BaseReferences<
                    i0.GeneratedDatabase,
                    i1.$SyncCursorsTable,
                    i1.SyncCursor
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCursorsTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i1.$SyncCursorsTable,
      i1.SyncCursor,
      i1.$$SyncCursorsTableFilterComposer,
      i1.$$SyncCursorsTableOrderingComposer,
      i1.$$SyncCursorsTableAnnotationComposer,
      $$SyncCursorsTableCreateCompanionBuilder,
      $$SyncCursorsTableUpdateCompanionBuilder,
      (
        i1.SyncCursor,
        i0.BaseReferences<
          i0.GeneratedDatabase,
          i1.$SyncCursorsTable,
          i1.SyncCursor
        >,
      ),
      i1.SyncCursor,
      i0.PrefetchHooks Function()
    >;
typedef $$CachedResponsesTableCreateCompanionBuilder =
    i1.CachedResponsesCompanion Function({
      required String key,
      required i3.Json body,
      required DateTime savedAt,
      i0.Value<int> rowid,
    });
typedef $$CachedResponsesTableUpdateCompanionBuilder =
    i1.CachedResponsesCompanion Function({
      i0.Value<String> key,
      i0.Value<i3.Json> body,
      i0.Value<DateTime> savedAt,
      i0.Value<int> rowid,
    });

class $$CachedResponsesTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$CachedResponsesTable> {
  $$CachedResponsesTableFilterComposer({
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

  i0.ColumnWithTypeConverterFilters<i3.Json, i3.Json, String> get body =>
      $composableBuilder(
        column: $table.body,
        builder: (column) => i0.ColumnWithTypeConverterFilters(column),
      );

  i0.ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$CachedResponsesTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$CachedResponsesTable> {
  $$CachedResponsesTableOrderingComposer({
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

  i0.ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$CachedResponsesTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i1.$CachedResponsesTable> {
  $$CachedResponsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  i0.GeneratedColumnWithTypeConverter<i3.Json, String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$CachedResponsesTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i1.$CachedResponsesTable,
          i1.CachedResponse,
          i1.$$CachedResponsesTableFilterComposer,
          i1.$$CachedResponsesTableOrderingComposer,
          i1.$$CachedResponsesTableAnnotationComposer,
          $$CachedResponsesTableCreateCompanionBuilder,
          $$CachedResponsesTableUpdateCompanionBuilder,
          (
            i1.CachedResponse,
            i0.BaseReferences<
              i0.GeneratedDatabase,
              i1.$CachedResponsesTable,
              i1.CachedResponse
            >,
          ),
          i1.CachedResponse,
          i0.PrefetchHooks Function()
        > {
  $$CachedResponsesTableTableManager(
    i0.GeneratedDatabase db,
    i1.$CachedResponsesTable table,
  ) : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              i1.$$CachedResponsesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              i1.$$CachedResponsesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => i1
              .$$CachedResponsesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                i0.Value<String> key = const i0.Value.absent(),
                i0.Value<i3.Json> body = const i0.Value.absent(),
                i0.Value<DateTime> savedAt = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.CachedResponsesCompanion(
                key: key,
                body: body,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required i3.Json body,
                required DateTime savedAt,
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i1.CachedResponsesCompanion.insert(
                key: key,
                body: body,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<i1.$CachedResponsesTable, i1.CachedResponse>(
                    table,
                  ),
                  i0.BaseReferences<
                    i0.GeneratedDatabase,
                    i1.$CachedResponsesTable,
                    i1.CachedResponse
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedResponsesTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i1.$CachedResponsesTable,
      i1.CachedResponse,
      i1.$$CachedResponsesTableFilterComposer,
      i1.$$CachedResponsesTableOrderingComposer,
      i1.$$CachedResponsesTableAnnotationComposer,
      $$CachedResponsesTableCreateCompanionBuilder,
      $$CachedResponsesTableUpdateCompanionBuilder,
      (
        i1.CachedResponse,
        i0.BaseReferences<
          i0.GeneratedDatabase,
          i1.$CachedResponsesTable,
          i1.CachedResponse
        >,
      ),
      i1.CachedResponse,
      i0.PrefetchHooks Function()
    >;
i0.Index get outboxRecord => i0.Index(
  'outbox_record',
  'CREATE INDEX outbox_record ON outbox_entries (collection, record_id)',
);

class $OutboxEntriesTable extends i2.OutboxEntries
    with i0.TableInfo<$OutboxEntriesTable, i1.OutboxEntry> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _positionMeta = const i0.VerificationMeta(
    'position',
  );
  @override
  late final i0.GeneratedColumn<int> position = i0.GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: i0.DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const i0.VerificationMeta _idMeta = const i0.VerificationMeta('id');
  @override
  late final i0.GeneratedColumn<String> id = i0.GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const i0.VerificationMeta _collectionMeta = const i0.VerificationMeta(
    'collection',
  );
  @override
  late final i0.GeneratedColumn<String> collection = i0.GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _recordIdMeta = const i0.VerificationMeta(
    'recordId',
  );
  @override
  late final i0.GeneratedColumn<String> recordId = i0.GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i2.OutboxAction, String>
  action = i0.GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<i2.OutboxAction>(i1.$OutboxEntriesTable.$converteraction);
  @override
  late final i0.GeneratedColumnWithTypeConverter<i3.Json, String> body =
      i0.GeneratedColumn<String>(
        'body',
        aliasedName,
        false,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<i3.Json>(i1.$OutboxEntriesTable.$converterbody);
  static const i0.VerificationMeta _attemptsMeta = const i0.VerificationMeta(
    'attempts',
  );
  @override
  late final i0.GeneratedColumn<int> attempts = i0.GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: i0.DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const i4.Constant(0),
  );
  static const i0.VerificationMeta _errorMeta = const i0.VerificationMeta(
    'error',
  );
  @override
  late final i0.GeneratedColumn<String> error = i0.GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _isRefusedMeta = const i0.VerificationMeta(
    'isRefused',
  );
  @override
  late final i0.GeneratedColumn<bool> isRefused = i0.GeneratedColumn<bool>(
    'is_refused',
    aliasedName,
    false,
    type: i0.DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'CHECK ("is_refused" IN (0, 1))',
    ),
    defaultValue: const i4.Constant(false),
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
        clientDefault: i5.utcNow,
      );
  @override
  List<i0.GeneratedColumn> get $columns => [
    position,
    id,
    collection,
    recordId,
    action,
    body,
    attempts,
    error,
    isRefused,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('is_refused')) {
      context.handle(
        _isRefusedMeta,
        isRefused.isAcceptableOrUnknown(data['is_refused']!, _isRefusedMeta),
      );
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
  Set<i0.GeneratedColumn> get $primaryKey => {position};
  @override
  i1.OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.OutboxEntry(
      position: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      id: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      collection: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      action: i1.$OutboxEntriesTable.$converteraction.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}action'],
        )!,
      ),
      body: i1.$OutboxEntriesTable.$converterbody.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}body'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      error: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      isRefused: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.bool,
        data['${effectivePrefix}is_refused'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }

  static i0.JsonTypeConverter2<i2.OutboxAction, String, String>
  $converteraction = const i0.EnumNameConverter<i2.OutboxAction>(
    i2.OutboxAction.values,
  );
  static i0.JsonTypeConverter2<i3.Json, String, Object?> $converterbody =
      const i5.JsonColumn();
}

class OutboxEntry extends i0.DataClass
    implements i0.Insertable<i1.OutboxEntry> {
  /// The order in which the changes were made.
  final int position;

  /// Sent as `Idempotency-Key`. A server that supports it does not execute a
  /// repeated request twice.
  final String id;

  /// Which data it is, such as `tasks`.
  final String collection;
  final String recordId;
  final i2.OutboxAction action;
  final i3.Json body;

  /// How often sending was tried. 0 means the server cannot know about it.
  final int attempts;

  /// Why the last try failed.
  final String? error;

  /// The server refused the change, so trying again does not help.
  final bool isRefused;
  final DateTime createdAt;
  const OutboxEntry({
    required this.position,
    required this.id,
    required this.collection,
    required this.recordId,
    required this.action,
    required this.body,
    required this.attempts,
    this.error,
    required this.isRefused,
    required this.createdAt,
  });
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    map['position'] = i0.Variable<int>(position);
    map['id'] = i0.Variable<String>(id);
    map['collection'] = i0.Variable<String>(collection);
    map['record_id'] = i0.Variable<String>(recordId);
    {
      map['action'] = i0.Variable<String>(
        i1.$OutboxEntriesTable.$converteraction.toSql(action),
      );
    }
    {
      map['body'] = i0.Variable<String>(
        i1.$OutboxEntriesTable.$converterbody.toSql(body),
      );
    }
    map['attempts'] = i0.Variable<int>(attempts);
    if (!nullToAbsent || error != null) {
      map['error'] = i0.Variable<String>(error);
    }
    map['is_refused'] = i0.Variable<bool>(isRefused);
    map['created_at'] = i0.Variable<DateTime>(createdAt);
    return map;
  }

  i1.OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return i1.OutboxEntriesCompanion(
      position: i0.Value(position),
      id: i0.Value(id),
      collection: i0.Value(collection),
      recordId: i0.Value(recordId),
      action: i0.Value(action),
      body: i0.Value(body),
      attempts: i0.Value(attempts),
      error: error == null && nullToAbsent
          ? const i0.Value.absent()
          : i0.Value(error),
      isRefused: i0.Value(isRefused),
      createdAt: i0.Value(createdAt),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    i0.ValueSerializer? serializer,
  }) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      position: serializer.fromJson<int>(json['position']),
      id: serializer.fromJson<String>(json['id']),
      collection: serializer.fromJson<String>(json['collection']),
      recordId: serializer.fromJson<String>(json['recordId']),
      action: i1.$OutboxEntriesTable.$converteraction.fromJson(
        serializer.fromJson<String>(json['action']),
      ),
      body: i1.$OutboxEntriesTable.$converterbody.fromJson(
        serializer.fromJson<Object?>(json['body']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      error: serializer.fromJson<String?>(json['error']),
      isRefused: serializer.fromJson<bool>(json['isRefused']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({i0.ValueSerializer? serializer}) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'id': serializer.toJson<String>(id),
      'collection': serializer.toJson<String>(collection),
      'recordId': serializer.toJson<String>(recordId),
      'action': serializer.toJson<String>(
        i1.$OutboxEntriesTable.$converteraction.toJson(action),
      ),
      'body': serializer.toJson<Object?>(
        i1.$OutboxEntriesTable.$converterbody.toJson(body),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'error': serializer.toJson<String?>(error),
      'isRefused': serializer.toJson<bool>(isRefused),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  i1.OutboxEntry copyWith({
    int? position,
    String? id,
    String? collection,
    String? recordId,
    i2.OutboxAction? action,
    i3.Json? body,
    int? attempts,
    i0.Value<String?> error = const i0.Value.absent(),
    bool? isRefused,
    DateTime? createdAt,
  }) => i1.OutboxEntry(
    position: position ?? this.position,
    id: id ?? this.id,
    collection: collection ?? this.collection,
    recordId: recordId ?? this.recordId,
    action: action ?? this.action,
    body: body ?? this.body,
    attempts: attempts ?? this.attempts,
    error: error.present ? error.value : this.error,
    isRefused: isRefused ?? this.isRefused,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxEntry copyWithCompanion(i1.OutboxEntriesCompanion data) {
    return OutboxEntry(
      position: data.position.present ? data.position.value : this.position,
      id: data.id.present ? data.id.value : this.id,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      action: data.action.present ? data.action.value : this.action,
      body: data.body.present ? data.body.value : this.body,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      error: data.error.present ? data.error.value : this.error,
      isRefused: data.isRefused.present ? data.isRefused.value : this.isRefused,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('position: $position, ')
          ..write('id: $id, ')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('action: $action, ')
          ..write('body: $body, ')
          ..write('attempts: $attempts, ')
          ..write('error: $error, ')
          ..write('isRefused: $isRefused, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    position,
    id,
    collection,
    recordId,
    action,
    body,
    attempts,
    error,
    isRefused,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is i1.OutboxEntry &&
          other.position == this.position &&
          other.id == this.id &&
          other.collection == this.collection &&
          other.recordId == this.recordId &&
          other.action == this.action &&
          other.body == this.body &&
          other.attempts == this.attempts &&
          other.error == this.error &&
          other.isRefused == this.isRefused &&
          other.createdAt == this.createdAt);
}

class OutboxEntriesCompanion extends i0.UpdateCompanion<i1.OutboxEntry> {
  final i0.Value<int> position;
  final i0.Value<String> id;
  final i0.Value<String> collection;
  final i0.Value<String> recordId;
  final i0.Value<i2.OutboxAction> action;
  final i0.Value<i3.Json> body;
  final i0.Value<int> attempts;
  final i0.Value<String?> error;
  final i0.Value<bool> isRefused;
  final i0.Value<DateTime> createdAt;
  const OutboxEntriesCompanion({
    this.position = const i0.Value.absent(),
    this.id = const i0.Value.absent(),
    this.collection = const i0.Value.absent(),
    this.recordId = const i0.Value.absent(),
    this.action = const i0.Value.absent(),
    this.body = const i0.Value.absent(),
    this.attempts = const i0.Value.absent(),
    this.error = const i0.Value.absent(),
    this.isRefused = const i0.Value.absent(),
    this.createdAt = const i0.Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    this.position = const i0.Value.absent(),
    required String id,
    required String collection,
    required String recordId,
    required i2.OutboxAction action,
    required i3.Json body,
    this.attempts = const i0.Value.absent(),
    this.error = const i0.Value.absent(),
    this.isRefused = const i0.Value.absent(),
    this.createdAt = const i0.Value.absent(),
  }) : id = i0.Value(id),
       collection = i0.Value(collection),
       recordId = i0.Value(recordId),
       action = i0.Value(action),
       body = i0.Value(body);
  static i0.Insertable<i1.OutboxEntry> custom({
    i0.Expression<int>? position,
    i0.Expression<String>? id,
    i0.Expression<String>? collection,
    i0.Expression<String>? recordId,
    i0.Expression<String>? action,
    i0.Expression<String>? body,
    i0.Expression<int>? attempts,
    i0.Expression<String>? error,
    i0.Expression<bool>? isRefused,
    i0.Expression<DateTime>? createdAt,
  }) {
    return i0.RawValuesInsertable({
      if (position != null) 'position': position,
      if (id != null) 'id': id,
      if (collection != null) 'collection': collection,
      if (recordId != null) 'record_id': recordId,
      if (action != null) 'action': action,
      if (body != null) 'body': body,
      if (attempts != null) 'attempts': attempts,
      if (error != null) 'error': error,
      if (isRefused != null) 'is_refused': isRefused,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  i1.OutboxEntriesCompanion copyWith({
    i0.Value<int>? position,
    i0.Value<String>? id,
    i0.Value<String>? collection,
    i0.Value<String>? recordId,
    i0.Value<i2.OutboxAction>? action,
    i0.Value<i3.Json>? body,
    i0.Value<int>? attempts,
    i0.Value<String?>? error,
    i0.Value<bool>? isRefused,
    i0.Value<DateTime>? createdAt,
  }) {
    return i1.OutboxEntriesCompanion(
      position: position ?? this.position,
      id: id ?? this.id,
      collection: collection ?? this.collection,
      recordId: recordId ?? this.recordId,
      action: action ?? this.action,
      body: body ?? this.body,
      attempts: attempts ?? this.attempts,
      error: error ?? this.error,
      isRefused: isRefused ?? this.isRefused,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (position.present) {
      map['position'] = i0.Variable<int>(position.value);
    }
    if (id.present) {
      map['id'] = i0.Variable<String>(id.value);
    }
    if (collection.present) {
      map['collection'] = i0.Variable<String>(collection.value);
    }
    if (recordId.present) {
      map['record_id'] = i0.Variable<String>(recordId.value);
    }
    if (action.present) {
      map['action'] = i0.Variable<String>(
        i1.$OutboxEntriesTable.$converteraction.toSql(action.value),
      );
    }
    if (body.present) {
      map['body'] = i0.Variable<String>(
        i1.$OutboxEntriesTable.$converterbody.toSql(body.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = i0.Variable<int>(attempts.value);
    }
    if (error.present) {
      map['error'] = i0.Variable<String>(error.value);
    }
    if (isRefused.present) {
      map['is_refused'] = i0.Variable<bool>(isRefused.value);
    }
    if (createdAt.present) {
      map['created_at'] = i0.Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('position: $position, ')
          ..write('id: $id, ')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('action: $action, ')
          ..write('body: $body, ')
          ..write('attempts: $attempts, ')
          ..write('error: $error, ')
          ..write('isRefused: $isRefused, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorsTable extends i2.SyncCursors
    with i0.TableInfo<$SyncCursorsTable, i1.SyncCursor> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _collectionMeta = const i0.VerificationMeta(
    'collection',
  );
  @override
  late final i0.GeneratedColumn<String> collection = i0.GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _cursorMeta = const i0.VerificationMeta(
    'cursor',
  );
  @override
  late final i0.GeneratedColumn<String> cursor = i0.GeneratedColumn<String>(
    'cursor',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _syncedAtMeta = const i0.VerificationMeta(
    'syncedAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> syncedAt =
      i0.GeneratedColumn<DateTime>(
        'synced_at',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<i0.GeneratedColumn> get $columns => [collection, cursor, syncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.SyncCursor> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {collection};
  @override
  i1.SyncCursor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.SyncCursor(
      collection: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}cursor'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $SyncCursorsTable createAlias(String alias) {
    return $SyncCursorsTable(attachedDatabase, alias);
  }
}

class SyncCursor extends i0.DataClass implements i0.Insertable<i1.SyncCursor> {
  final String collection;

  /// Whatever the server gives to continue from here. Often a time.
  final String? cursor;
  final DateTime syncedAt;
  const SyncCursor({
    required this.collection,
    this.cursor,
    required this.syncedAt,
  });
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    map['collection'] = i0.Variable<String>(collection);
    if (!nullToAbsent || cursor != null) {
      map['cursor'] = i0.Variable<String>(cursor);
    }
    map['synced_at'] = i0.Variable<DateTime>(syncedAt);
    return map;
  }

  i1.SyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return i1.SyncCursorsCompanion(
      collection: i0.Value(collection),
      cursor: cursor == null && nullToAbsent
          ? const i0.Value.absent()
          : i0.Value(cursor),
      syncedAt: i0.Value(syncedAt),
    );
  }

  factory SyncCursor.fromJson(
    Map<String, dynamic> json, {
    i0.ValueSerializer? serializer,
  }) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return SyncCursor(
      collection: serializer.fromJson<String>(json['collection']),
      cursor: serializer.fromJson<String?>(json['cursor']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({i0.ValueSerializer? serializer}) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'cursor': serializer.toJson<String?>(cursor),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
    };
  }

  i1.SyncCursor copyWith({
    String? collection,
    i0.Value<String?> cursor = const i0.Value.absent(),
    DateTime? syncedAt,
  }) => i1.SyncCursor(
    collection: collection ?? this.collection,
    cursor: cursor.present ? cursor.value : this.cursor,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  SyncCursor copyWithCompanion(i1.SyncCursorsCompanion data) {
    return SyncCursor(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursor(')
          ..write('collection: $collection, ')
          ..write('cursor: $cursor, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collection, cursor, syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is i1.SyncCursor &&
          other.collection == this.collection &&
          other.cursor == this.cursor &&
          other.syncedAt == this.syncedAt);
}

class SyncCursorsCompanion extends i0.UpdateCompanion<i1.SyncCursor> {
  final i0.Value<String> collection;
  final i0.Value<String?> cursor;
  final i0.Value<DateTime> syncedAt;
  final i0.Value<int> rowid;
  const SyncCursorsCompanion({
    this.collection = const i0.Value.absent(),
    this.cursor = const i0.Value.absent(),
    this.syncedAt = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  SyncCursorsCompanion.insert({
    required String collection,
    this.cursor = const i0.Value.absent(),
    required DateTime syncedAt,
    this.rowid = const i0.Value.absent(),
  }) : collection = i0.Value(collection),
       syncedAt = i0.Value(syncedAt);
  static i0.Insertable<i1.SyncCursor> custom({
    i0.Expression<String>? collection,
    i0.Expression<String>? cursor,
    i0.Expression<DateTime>? syncedAt,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (cursor != null) 'cursor': cursor,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i1.SyncCursorsCompanion copyWith({
    i0.Value<String>? collection,
    i0.Value<String?>? cursor,
    i0.Value<DateTime>? syncedAt,
    i0.Value<int>? rowid,
  }) {
    return i1.SyncCursorsCompanion(
      collection: collection ?? this.collection,
      cursor: cursor ?? this.cursor,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (collection.present) {
      map['collection'] = i0.Variable<String>(collection.value);
    }
    if (cursor.present) {
      map['cursor'] = i0.Variable<String>(cursor.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = i0.Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorsCompanion(')
          ..write('collection: $collection, ')
          ..write('cursor: $cursor, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedResponsesTable extends i2.CachedResponses
    with i0.TableInfo<$CachedResponsesTable, i1.CachedResponse> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedResponsesTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _keyMeta = const i0.VerificationMeta('key');
  @override
  late final i0.GeneratedColumn<String> key = i0.GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i3.Json, String> body =
      i0.GeneratedColumn<String>(
        'body',
        aliasedName,
        false,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<i3.Json>(i1.$CachedResponsesTable.$converterbody);
  static const i0.VerificationMeta _savedAtMeta = const i0.VerificationMeta(
    'savedAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> savedAt =
      i0.GeneratedColumn<DateTime>(
        'saved_at',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<i0.GeneratedColumn> get $columns => [key, body, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_responses';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.CachedResponse> instance, {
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
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {key};
  @override
  i1.CachedResponse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.CachedResponse(
      key: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      body: i1.$CachedResponsesTable.$converterbody.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}body'],
        )!,
      ),
      savedAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $CachedResponsesTable createAlias(String alias) {
    return $CachedResponsesTable(attachedDatabase, alias);
  }

  static i0.JsonTypeConverter2<i3.Json, String, Object?> $converterbody =
      const i5.JsonColumn();
}

class CachedResponse extends i0.DataClass
    implements i0.Insertable<i1.CachedResponse> {
  final String key;
  final i3.Json body;
  final DateTime savedAt;
  const CachedResponse({
    required this.key,
    required this.body,
    required this.savedAt,
  });
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    map['key'] = i0.Variable<String>(key);
    {
      map['body'] = i0.Variable<String>(
        i1.$CachedResponsesTable.$converterbody.toSql(body),
      );
    }
    map['saved_at'] = i0.Variable<DateTime>(savedAt);
    return map;
  }

  i1.CachedResponsesCompanion toCompanion(bool nullToAbsent) {
    return i1.CachedResponsesCompanion(
      key: i0.Value(key),
      body: i0.Value(body),
      savedAt: i0.Value(savedAt),
    );
  }

  factory CachedResponse.fromJson(
    Map<String, dynamic> json, {
    i0.ValueSerializer? serializer,
  }) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return CachedResponse(
      key: serializer.fromJson<String>(json['key']),
      body: i1.$CachedResponsesTable.$converterbody.fromJson(
        serializer.fromJson<Object?>(json['body']),
      ),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({i0.ValueSerializer? serializer}) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'body': serializer.toJson<Object?>(
        i1.$CachedResponsesTable.$converterbody.toJson(body),
      ),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  i1.CachedResponse copyWith({String? key, i3.Json? body, DateTime? savedAt}) =>
      i1.CachedResponse(
        key: key ?? this.key,
        body: body ?? this.body,
        savedAt: savedAt ?? this.savedAt,
      );
  CachedResponse copyWithCompanion(i1.CachedResponsesCompanion data) {
    return CachedResponse(
      key: data.key.present ? data.key.value : this.key,
      body: data.body.present ? data.body.value : this.body,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedResponse(')
          ..write('key: $key, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, body, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is i1.CachedResponse &&
          other.key == this.key &&
          other.body == this.body &&
          other.savedAt == this.savedAt);
}

class CachedResponsesCompanion extends i0.UpdateCompanion<i1.CachedResponse> {
  final i0.Value<String> key;
  final i0.Value<i3.Json> body;
  final i0.Value<DateTime> savedAt;
  final i0.Value<int> rowid;
  const CachedResponsesCompanion({
    this.key = const i0.Value.absent(),
    this.body = const i0.Value.absent(),
    this.savedAt = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  CachedResponsesCompanion.insert({
    required String key,
    required i3.Json body,
    required DateTime savedAt,
    this.rowid = const i0.Value.absent(),
  }) : key = i0.Value(key),
       body = i0.Value(body),
       savedAt = i0.Value(savedAt);
  static i0.Insertable<i1.CachedResponse> custom({
    i0.Expression<String>? key,
    i0.Expression<String>? body,
    i0.Expression<DateTime>? savedAt,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (key != null) 'key': key,
      if (body != null) 'body': body,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i1.CachedResponsesCompanion copyWith({
    i0.Value<String>? key,
    i0.Value<i3.Json>? body,
    i0.Value<DateTime>? savedAt,
    i0.Value<int>? rowid,
  }) {
    return i1.CachedResponsesCompanion(
      key: key ?? this.key,
      body: body ?? this.body,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (key.present) {
      map['key'] = i0.Variable<String>(key.value);
    }
    if (body.present) {
      map['body'] = i0.Variable<String>(
        i1.$CachedResponsesTable.$converterbody.toSql(body.value),
      );
    }
    if (savedAt.present) {
      map['saved_at'] = i0.Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedResponsesCompanion(')
          ..write('key: $key, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}
