import '../../../core/core.dart';
import '../data/activity_repository.dart';
import '../model/game_rules.dart';
import '../model/game_state.dart';

export '../model/game_state.dart';

/// The points the user wants to get every day.
final dailyGoalProvider = NotifierProvider<DailyGoalController, int>(
  DailyGoalController.new,
);

class DailyGoalController extends Notifier<int> {
  static const Pref<int> _goal = Pref('daily_goal', GameRules.defaultGoal);

  @override
  int build() => ref.watch(keyValueStoreProvider).read(_goal);

  Future<void> set(int goal) {
    state = goal;
    return ref.read(keyValueStoreProvider).write(_goal, goal);
  }
}

final _activitiesProvider = StreamProvider(
  (ref) => ref.watch(activityRepositoryProvider).watch(),
);

/// Level, streak and achievements of the user.
final gameProvider = Provider<AsyncValue<GameState>>((ref) {
  final goal = ref.watch(dailyGoalProvider);
  final today = ref.watch(todayProvider);
  return ref
      .watch(_activitiesProvider)
      .whenData(
        (data) => GameState.of(
          pointsByDay: data.pointsByDay,
          counts: data.counts,
          today: today,
          goal: goal,
        ),
      );
});
