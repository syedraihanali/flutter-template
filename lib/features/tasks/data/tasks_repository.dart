import '../../../core/data.dart';
import '../model/task_priority.dart';
import 'tasks_repository.drift.dart';
import 'tasks_table.dart';
import 'tasks_table.drift.dart';

export 'tasks_table.drift.dart' show Task;

/// All tasks on this device. Nothing here waits for the server: a change is
/// saved together with a note for the sync, see `Outbox`.
@DriftAccessor(tables: [Tasks])
class TasksRepository extends DatabaseAccessor<GeneratedDatabase>
    with $TasksRepositoryMixin {
  TasksRepository(super.attachedDatabase, this._outbox);

  /// The name of the data in the outbox and on the server.
  static const String collection = 'tasks';

  /// An iPhone keeps at most 64 notifications.
  static const int _maxReminders = 50;

  final Outbox _outbox;

  /// The finished tasks or the open ones, the most urgent first.
  Stream<List<Task>> watchAll({bool isDone = false, String search = ''}) {
    final query = select(tasks)
      ..where((t) => isDone ? t.doneAt.isNotNull() : t.doneAt.isNull());
    if (search.isNotEmpty) {
      query.where((t) => t.title.contains(search) | t.note.contains(search));
    }
    query.orderBy([
      if (isDone)
        (t) => OrderingTerm.desc(t.doneAt)
      else
        (t) => OrderingTerm.asc(t.dueAt, nulls: NullsOrder.last),
      (t) => OrderingTerm.desc(t.createdAt),
    ]);
    return query.watch();
  }

  /// Open tasks that are due before [end].
  Stream<List<Task>> watchDueBefore(DateTime end) =>
      (select(tasks)
            ..where(
              (t) =>
                  t.doneAt.isNull() & t.dueAt.isSmallerThanValue(end.toUtc()),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
          .watch();

  /// The next reminders that the phone has to know about.
  Stream<List<Task>> watchReminders() =>
      (select(tasks)
            ..where(
              (t) =>
                  t.doneAt.isNull() &
                  t.hasReminder &
                  t.dueAt.isNotNull() &
                  (t.dueAt.isBiggerThanValue(utcNow()) |
                      t.repeat.equalsValue(NotificationRepeat.never).not()),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.dueAt)])
            ..limit(_maxReminders))
          .watch();

  Future<Task?> find(String id) =>
      (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Adds a new task, or saves a changed one. The server only gets the fields
  /// that are different.
  Future<void> save(Task task) => transaction(() async {
    final old = await find(task.id);
    final changed = task.copyWith(updatedAt: utcNow());
    await into(tasks).insertOnConflictUpdate(changed.toCompanion(false));
    final json = toJson(changed);
    if (old == null) {
      await _outbox.add(collection, task.id, OutboxAction.create, json);
      return;
    }
    final before = toJson(old);
    await _outbox.add(collection, task.id, OutboxAction.update, {
      for (final MapEntry(:key, :value) in json.entries)
        if (value != before[key]) key: value,
    });
  });

  Future<void> remove(Task task) => transaction(() async {
    await (delete(tasks)..where((t) => t.id.equals(task.id))).go();
    await _outbox.add(collection, task.id, OutboxAction.delete);
  });

  // For the sync

  // `toCompanion(false)` also writes null. A plain `Task` would leave the old
  // value, so a reopened task would stay finished.
  Future<void> storeFromServer(List<Json> records) => batch(
    (batch) => batch.insertAllOnConflictUpdate(tasks, [
      for (final json in records) fromJson(json).toCompanion(false),
    ]),
  );

  Future<void> removeFromServer(List<String> ids) =>
      (delete(tasks)..where((t) => t.id.isIn(ids))).go();

  /// What the server gets.
  static Json toJson(Task task) => {
    'title': task.title,
    'note': task.note,
    'priority': task.priority.name,
    'due_at': task.dueAt?.toUtc().toIso8601String(),
    'has_reminder': task.hasReminder,
    'repeat': task.repeat.name,
    'done_at': task.doneAt?.toUtc().toIso8601String(),
    'created_at': task.createdAt.toUtc().toIso8601String(),
    'updated_at': task.updatedAt.toUtc().toIso8601String(),
  };

  static Task fromJson(Json json) => Task(
    id: json.requireString('id'),
    title: json.getString('title'),
    note: json.getString('note'),
    priority: json.getEnum(
      'priority',
      TaskPriority.values,
      or: TaskPriority.normal,
    ),
    dueAt: json.getDateOrNull('due_at'),
    hasReminder: json.getBool('has_reminder'),
    repeat: json.getEnum(
      'repeat',
      NotificationRepeat.values,
      or: NotificationRepeat.never,
    ),
    doneAt: json.getDateOrNull('done_at'),
    createdAt: json.getDate('created_at', or: utcNow()),
    updatedAt: json.getDate('updated_at', or: utcNow()),
  );
}

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) =>
      TasksRepository(ref.watch(databaseProvider), ref.watch(outboxProvider)),
);
