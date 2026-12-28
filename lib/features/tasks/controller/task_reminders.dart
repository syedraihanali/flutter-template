import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../data/tasks_repository.dart';

final _channel = NotificationChannel(
  id: 'tasks',
  name: (l10n) => l10n.tasksChannel,
);

/// Keeps the reminders of the phone equal to the tasks.
///
/// It looks at the database and not at single changes. So a task that was
/// changed on another device, restored or moved to the next day gets the right
/// reminder without any extra code.
final taskRemindersProvider = Provider<TaskReminders>((ref) {
  final reminders = TaskReminders(ref.watch(notificationsProvider));
  final subscription = ref
      .watch(tasksRepositoryProvider)
      .watchReminders()
      .listen(reminders.update);
  ref.onDispose(subscription.cancel);
  return reminders;
});

final class TaskReminders {
  TaskReminders(this._notifications);

  final Notifications _notifications;
  final Mutex _changes = Mutex();

  /// What the phone knows since the app was started, by the id of the task.
  Map<String, Task> _planned = {};

  static String _id(String taskId) => 'task-$taskId';

  Future<void> update(List<Task> tasks) => _changes.run(() async {
    final wanted = {for (final task in tasks) task.id: task};
    for (final id in _planned.keys) {
      if (!wanted.containsKey(id)) await _notifications.cancel(_id(id));
    }
    for (final task in wanted.values) {
      if (_isSame(_planned[task.id], task)) continue;
      await _notifications.schedule(
        AppNotification(
          id: _id(task.id),
          title: task.title,
          text: task.note.orNull,
          link: Routes.task(task.id),
          channel: _channel,
        ),
        task.dueAt!,
        repeat: task.repeat,
      );
    }
    _planned = wanted;
  });

  Future<void> cancelAll() => update(const []);

  static bool _isSame(Task? a, Task b) =>
      a != null &&
      a.title == b.title &&
      a.note == b.note &&
      a.dueAt == b.dueAt &&
      a.repeat == b.repeat;
}
