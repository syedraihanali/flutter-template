import '../../../core/core.dart';
import '../../../core/data.dart' show Value, outboxProvider;
import '../data/tasks_repository.dart';
import '../model/task_priority.dart';

/// What the user looks for on the tasks page.
@immutable
final class TaskFilter {
  const TaskFilter({this.search = '', this.isDone = false});

  final String search;

  /// Shows the finished tasks instead of the open ones.
  final bool isDone;
}

final taskFilterProvider = NotifierProvider<TaskFilterController, TaskFilter>(
  TaskFilterController.new,
);

class TaskFilterController extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => const TaskFilter();

  void search(String text) =>
      state = TaskFilter(search: text, isDone: state.isDone);

  void showDone({required bool isDone}) =>
      state = TaskFilter(search: state.search, isDone: isDone);
}

/// The tasks that fit to the filter. It changes by itself with the database.
final tasksProvider = StreamProvider.autoDispose<List<Task>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  return ref
      .watch(tasksRepositoryProvider)
      .watchAll(isDone: filter.isDone, search: filter.search);
});

/// One task, or null when it does not exist.
final taskProvider = FutureProvider.autoDispose.family<Task?, String>(
  (ref, id) => ref.watch(tasksRepositoryProvider).find(id),
);

/// The tasks with changes that are not on the server yet.
final waitingTaskIdsProvider = StreamProvider.autoDispose<Set<String>>(
  (ref) =>
      ref.watch(outboxProvider).watchWaitingIds(TasksRepository.collection),
);

/// Open tasks that are due today or were due before.
final dueTodayProvider = StreamProvider<List<Task>>(
  (ref) => ref
      .watch(tasksRepositoryProvider)
      .watchDueBefore(ref.watch(todayProvider).dayEnd),
);

/// The number on the tab.
final Provider<int> dueTodayCountProvider = Provider(
  (ref) => ref.watch(dueTodayProvider).value?.length ?? 0,
);

/// What the user can do with tasks. It tells the other features about it, such
/// as gamification, without knowing them.
final taskActionsProvider = Provider<TaskActions>(TaskActions.new);

final class TaskActions {
  const TaskActions(this._ref);

  final Ref _ref;

  TasksRepository get _repository => _ref.read(tasksRepositoryProvider);
  AppEvents get _events => _ref.read(eventsProvider);

  /// An empty task for the form. It is not saved yet.
  static Task blank() {
    final now = clock.now().toUtc();
    return Task(
      id: Id.create(),
      title: '',
      note: '',
      priority: TaskPriority.normal,
      hasReminder: false,
      repeat: NotificationRepeat.never,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> add(Task task) async {
    await _repository.save(task);
    _events.emit('task_created', {'id': task.id});
  }

  Future<void> save(Task task) => _repository.save(task);

  /// A repeated task is never finished. It moves to the next time instead.
  Future<void> setDone(Task task, {required bool isDone}) async {
    final next = isDone ? _nextDue(task) : null;
    await _repository.save(
      next == null
          ? task.copyWith(doneAt: Value(isDone ? clock.now().toUtc() : null))
          : task.copyWith(dueAt: Value(next.toUtc())),
    );
    _events.emit(isDone ? 'task_completed' : 'task_reopened', {
      'id': next == null ? task.id : '${task.id}@${task.dueAt!.isoDay}',
    });
  }

  Future<void> remove(Task task) => _repository.remove(task);

  /// Brings back a deleted task.
  Future<void> restore(Task task) => _repository.save(task);

  static DateTime? _nextDue(Task task) {
    final due = task.dueAt?.toLocal();
    if (due == null || task.repeat == NotificationRepeat.never) return null;
    final now = clock.now();
    // Finished early: not the same time again.
    final after = due.isAfter(now) ? due : now;
    return nextTime(due, task.repeat, after.add(const Duration(minutes: 1)));
  }
}
