// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:drift/src/runtime/api/runtime_api.dart' as i1;
import 'package:template_flutter/features/tasks/data/tasks_table.drift.dart'
    as i2;
import 'package:drift/internal/modular.dart' as i3;

mixin $TasksRepositoryMixin on i0.DatabaseAccessor<i1.GeneratedDatabase> {
  i2.$TasksTable get tasks =>
      i3.ReadDatabaseContainer(attachedDatabase)
          .resultSet<i2.$TasksTable>('tasks');
  TasksRepositoryManager get managers => TasksRepositoryManager(this);
}

class TasksRepositoryManager {
  final $TasksRepositoryMixin _db;
  TasksRepositoryManager(this._db);
  i2.$$TasksTableTableManager get tasks =>
      i2.$$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
}
