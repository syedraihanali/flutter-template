import '../../../core/data.dart';
import '../model/task_priority.dart';

@DataClassName('Task')
@TableIndex(name: 'tasks_due', columns: {#dueAt})
class Tasks extends Table with RecordColumns {
  TextColumn get title => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get priority =>
      textEnum<TaskPriority>().withDefault(const Constant('normal'))();
  DateTimeColumn get dueAt => dateTime().nullable()();

  /// Whether the phone reminds the user at [dueAt].
  BoolColumn get hasReminder => boolean().withDefault(const Constant(false))();
  TextColumn get repeat =>
      textEnum<NotificationRepeat>().withDefault(const Constant('never'))();

  /// Null means it is open.
  DateTimeColumn get doneAt => dateTime().nullable()();
}
