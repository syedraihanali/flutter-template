// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:template_flutter/core/database/core_tables.drift.dart' as i1;
import 'package:template_flutter/features/tasks/data/tasks_table.drift.dart'
    as i2;
import 'package:template_flutter/features/gamification/data/activity_table.drift.dart'
    as i3;

abstract class $AppDatabase extends i0.GeneratedDatabase {
  $AppDatabase(i0.QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final i1.$OutboxEntriesTable outboxEntries = i1.$OutboxEntriesTable(
    this,
  );
  late final i1.$SyncCursorsTable syncCursors = i1.$SyncCursorsTable(this);
  late final i1.$CachedResponsesTable cachedResponses = i1
      .$CachedResponsesTable(this);
  late final i2.$TasksTable tasks = i2.$TasksTable(this);
  late final i3.$ActivitiesTable activities = i3.$ActivitiesTable(this);
  @override
  Iterable<i0.TableInfo<i0.Table, Object?>> get allTables =>
      allSchemaEntities.whereType<i0.TableInfo<i0.Table, Object?>>();
  @override
  List<i0.DatabaseSchemaEntity> get allSchemaEntities => [
    outboxEntries,
    syncCursors,
    cachedResponses,
    tasks,
    activities,
    i1.outboxRecord,
    i2.tasksDue,
    i3.activitiesDay,
  ];
  @override
  i0.DriftDatabaseOptions get options =>
      const i0.DriftDatabaseOptions(storeDateTimeAsText: true);
}

class $AppDatabaseManager {
  final $AppDatabase _db;
  $AppDatabaseManager(this._db);
  i1.$$OutboxEntriesTableTableManager get outboxEntries =>
      i1.$$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  i1.$$SyncCursorsTableTableManager get syncCursors =>
      i1.$$SyncCursorsTableTableManager(_db, _db.syncCursors);
  i1.$$CachedResponsesTableTableManager get cachedResponses =>
      i1.$$CachedResponsesTableTableManager(_db, _db.cachedResponses);
  i2.$$TasksTableTableManager get tasks =>
      i2.$$TasksTableTableManager(_db, _db.tasks);
  i3.$$ActivitiesTableTableManager get activities =>
      i3.$$ActivitiesTableTableManager(_db, _db.activities);
}
