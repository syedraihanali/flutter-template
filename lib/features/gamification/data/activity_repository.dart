import '../../../core/data.dart';
import '../model/game_rules.dart';
import 'activity_repository.drift.dart';
import 'activity_table.dart';
import 'activity_table.drift.dart';

@DriftAccessor(tables: [Activities])
class ActivityRepository extends DatabaseAccessor<GeneratedDatabase>
    with $ActivityRepositoryMixin {
  ActivityRepository(super.attachedDatabase);

  /// Gives or takes the points for an event. Other events are ignored.
  Future<void> record(AppEvent event) async {
    final undone = GameRules.undo[event.name];
    if (undone != null) {
      await (delete(
        activities,
      )..where((a) => a.key.equals(_key(undone, event)))).go();
      return;
    }
    final points = GameRules.points[event.name];
    if (points == null) return;
    await into(activities).insert(
      ActivitiesCompanion.insert(
        key: _key(event.name, event),
        name: event.name,
        points: points,
        day: clock.now().isoDay,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  static String _key(String name, AppEvent event) =>
      '$name:${event.data['id'] ?? Id.create()}';

  /// The points of every active day and how often each event happened.
  Stream<({Map<String, int> pointsByDay, Map<String, int> counts})> watch() {
    final points = activities.points.sum();
    final count = activities.key.count();
    final query = selectOnly(activities)
      ..addColumns([activities.day, activities.name, points, count])
      ..groupBy([activities.day, activities.name]);
    return query.watch().map((rows) {
      final pointsByDay = <String, int>{};
      final counts = <String, int>{};
      for (final row in rows) {
        final day = row.read(activities.day)!;
        final name = row.read(activities.name)!;
        pointsByDay[day] = (pointsByDay[day] ?? 0) + row.read(points)!;
        counts[name] = (counts[name] ?? 0) + row.read(count)!;
      }
      return (pointsByDay: pointsByDay, counts: counts);
    });
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => ActivityRepository(ref.watch(databaseProvider)),
);
