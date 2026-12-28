// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:drift/src/runtime/api/runtime_api.dart' as i1;
import 'package:template_flutter/core/database/core_tables.drift.dart' as i2;
import 'package:drift/internal/modular.dart' as i3;

mixin $OutboxMixin on i0.DatabaseAccessor<i1.GeneratedDatabase> {
  i2.$OutboxEntriesTable get outboxEntries =>
      i3.ReadDatabaseContainer(attachedDatabase)
          .resultSet<i2.$OutboxEntriesTable>('outbox_entries');
  OutboxManager get managers => OutboxManager(this);
}

class OutboxManager {
  final $OutboxMixin _db;
  OutboxManager(this._db);
  i2.$$OutboxEntriesTableTableManager get outboxEntries =>
      i2.$$OutboxEntriesTableTableManager(
        _db.attachedDatabase,
        _db.outboxEntries,
      );
}
