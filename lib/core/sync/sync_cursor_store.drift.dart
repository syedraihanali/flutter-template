// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:drift/src/runtime/api/runtime_api.dart' as i1;
import 'package:template_flutter/core/database/core_tables.drift.dart' as i2;
import 'package:drift/internal/modular.dart' as i3;

mixin $SyncCursorStoreMixin on i0.DatabaseAccessor<i1.GeneratedDatabase> {
  i2.$SyncCursorsTable get syncCursors =>
      i3.ReadDatabaseContainer(attachedDatabase)
          .resultSet<i2.$SyncCursorsTable>('sync_cursors');
  SyncCursorStoreManager get managers => SyncCursorStoreManager(this);
}

class SyncCursorStoreManager {
  final $SyncCursorStoreMixin _db;
  SyncCursorStoreManager(this._db);
  i2.$$SyncCursorsTableTableManager get syncCursors =>
      i2.$$SyncCursorsTableTableManager(_db.attachedDatabase, _db.syncCursors);
}
