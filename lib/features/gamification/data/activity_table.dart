import '../../../core/data.dart';

/// Everything the user got points for.
@DataClassName('Activity')
@TableIndex(name: 'activities_day', columns: {#day})
class Activities extends Table {
  /// The event and its `id`, such as `task_completed:42`. The same thing cannot
  /// count twice.
  TextColumn get key => text()();
  TextColumn get name => text()();
  IntColumn get points => integer()();

  /// The day of the user, such as `2026-05-01`. A streak is about days on the
  /// calendar, not about UTC.
  TextColumn get day => text()();
  DateTimeColumn get createdAt => dateTime().clientDefault(utcNow)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
