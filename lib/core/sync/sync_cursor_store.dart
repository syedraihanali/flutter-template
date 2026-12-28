import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/core_tables.dart';
import '../database/core_tables.drift.dart';
import '../database/database.dart';
import 'sync_cursor_store.drift.dart';

/// Remembers how far each collection has been downloaded.
@DriftAccessor(tables: [SyncCursors])
class SyncCursorStore extends DatabaseAccessor<GeneratedDatabase>
    with $SyncCursorStoreMixin {
  SyncCursorStore(super.attachedDatabase);

  Future<String?> read(String collection) async =>
      (await (select(syncCursors)
                ..where((row) => row.collection.equals(collection)))
              .getSingleOrNull())
          ?.cursor;

  Future<void> save(String collection, String? cursor) =>
      into(syncCursors).insertOnConflictUpdate(
        SyncCursorsCompanion.insert(
          collection: collection,
          cursor: Value(cursor),
          syncedAt: utcNow(),
        ),
      );

  /// The next sync downloads everything again.
  Future<void> reset() => delete(syncCursors).go();

  Future<DateTime?> lastSyncedAt() async {
    final rows = await select(syncCursors).get();
    return rows.isEmpty
        ? null
        : rows
              .map((row) => row.syncedAt)
              .reduce((a, b) => a.isAfter(b) ? a : b);
  }
}

final syncCursorStoreProvider = Provider<SyncCursorStore>(
  (ref) => SyncCursorStore(ref.watch(databaseProvider)),
);
