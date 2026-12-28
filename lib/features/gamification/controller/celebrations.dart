import '../../../core/core.dart';
import '../model/game_rules.dart';
import 'game_controller.dart';

/// Something to be proud of.
sealed class Celebration {
  const Celebration();
}

final class LevelReached extends Celebration {
  const LevelReached(this.level);

  final int level;
}

final class GoalReached extends Celebration {
  const GoalReached();
}

final class AchievementReached extends Celebration {
  const AchievementReached(this.achievement);

  final Achievement achievement;
}

/// What still has to be celebrated, the next one first.
final celebrationsProvider =
    NotifierProvider<CelebrationsController, List<Celebration>>(
      CelebrationsController.new,
    );

class CelebrationsController extends Notifier<List<Celebration>> {
  @override
  List<Celebration> build() {
    ref.listen(gameProvider, (before, now) {
      final old = before?.value;
      final current = now.value;
      // The first value after the start is what the user already knows. A new
      // goal in the settings is no reason to celebrate either.
      if (old == null || current == null || old.goal != current.goal) return;
      final news = compare(old, current);
      if (news.isNotEmpty) state = [...state, ...news];
    });
    return const [];
  }

  /// The user has seen the first one.
  void next() => state = state.skip(1).toList();

  @visibleForTesting
  static List<Celebration> compare(GameState old, GameState now) => [
    if (now.level > old.level) LevelReached(now.level),
    if (now.isGoalReached && !old.isGoalReached) const GoalReached(),
    for (final achievement in GameRules.achievements)
      if (achievement.isReached(now) && !achievement.isReached(old))
        AchievementReached(achievement),
  ];
}
