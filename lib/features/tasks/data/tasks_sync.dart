import '../../../core/data.dart';
import 'tasks_repository.dart';

/// Syncs the tasks with `/tasks` on the server.
final class TasksSync extends RestSyncHandler {
  TasksSync(super.api, super.outbox, this._tasks);

  final TasksRepository _tasks;

  @override
  String get collection => TasksRepository.collection;

  @override
  String get path => '/tasks';

  @override
  Future<void> store(List<Json> records) => _tasks.storeFromServer(records);

  @override
  Future<void> removeAll(List<String> ids) => _tasks.removeFromServer(ids);
}
