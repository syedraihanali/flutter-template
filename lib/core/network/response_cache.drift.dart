// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:drift/src/runtime/api/runtime_api.dart' as i1;
import 'package:template_flutter/core/database/core_tables.drift.dart' as i2;
import 'package:drift/internal/modular.dart' as i3;

mixin $ResponseCacheMixin on i0.DatabaseAccessor<i1.GeneratedDatabase> {
  i2.$CachedResponsesTable get cachedResponses =>
      i3.ReadDatabaseContainer(attachedDatabase)
          .resultSet<i2.$CachedResponsesTable>('cached_responses');
  ResponseCacheManager get managers => ResponseCacheManager(this);
}

class ResponseCacheManager {
  final $ResponseCacheMixin _db;
  ResponseCacheManager(this._db);
  i2.$$CachedResponsesTableTableManager get cachedResponses =>
      i2.$$CachedResponsesTableTableManager(
        _db.attachedDatabase,
        _db.cachedResponses,
      );
}
