import 'package:drift/drift.dart';

import '../core/database/core_tables.dart';
import '../core/database/database.dart';
import '../features/gamification/data/activity_table.dart';
import '../features/tasks/data/tasks_table.dart';
import 'database.drift.dart';

/// The database of the app.
///
/// To add or change a table, follow docs/database.md. In short: change the
/// table, add 1 to [schemaVersion], run `dart run tool/generate.dart`, and
/// describe the change in [migration].
@DriftDatabase(
  tables: [
    // The core needs these three.
    OutboxEntries,
    SyncCursors,
    CachedResponses,
    // The features
    Tasks,
    Activities,
  ],
)
class AppDatabase extends $AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.open() : super(openDatabaseFile('app'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
