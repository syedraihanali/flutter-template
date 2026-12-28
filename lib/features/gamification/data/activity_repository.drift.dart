// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:drift/src/runtime/api/runtime_api.dart' as i1;
import 'package:template_flutter/features/gamification/data/activity_table.drift.dart'
    as i2;
import 'package:drift/internal/modular.dart' as i3;

mixin $ActivityRepositoryMixin on i0.DatabaseAccessor<i1.GeneratedDatabase> {
  i2.$ActivitiesTable get activities =>
      i3.ReadDatabaseContainer(attachedDatabase)
          .resultSet<i2.$ActivitiesTable>('activities');
  ActivityRepositoryManager get managers => ActivityRepositoryManager(this);
}

class ActivityRepositoryManager {
  final $ActivityRepositoryMixin _db;
  ActivityRepositoryManager(this._db);
  i2.$$ActivitiesTableTableManager get activities =>
      i2.$$ActivitiesTableTableManager(_db.attachedDatabase, _db.activities);
}
