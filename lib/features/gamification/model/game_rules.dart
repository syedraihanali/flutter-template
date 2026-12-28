import '../../../core/ui.dart';
import 'game_state.dart';

/// What the user gets points for. Change it for your app.
abstract final class GameRules {
  /// Points by the name of the event. Every `id` in an event counts only once,
  /// so checking a task again and again gives nothing.
  static const Map<String, int> points = {
    'task_created': 2,
    'task_completed': 10,
  };

  /// Events that take the points of another one back.
  static const Map<String, String> undo = {'task_reopened': 'task_completed'};

  /// The daily goals the user can choose from.
  static const List<int> goals = [10, 30, 50, 100];
  static const int defaultGoal = 30;

  /// The points at which a level starts: 0, 100, 300, 600, 1000. Every level
  /// takes 100 points more than the one before.
  static int startOf(int level) => 50 * level * (level - 1);

  static final List<Achievement> achievements = [
    Achievement(
      id: 'first_task',
      icon: Icons.flag_rounded,
      title: (l10n) => l10n.gamificationFirstTask,
      text: (l10n) => l10n.gamificationFirstTaskText,
      progress: (state) => state.countOf('task_completed') / 1,
    ),
    Achievement(
      id: 'ten_tasks',
      icon: Icons.checklist_rounded,
      title: (l10n) => l10n.gamificationTenTasks,
      text: (l10n) => l10n.gamificationTenTasksText,
      progress: (state) => state.countOf('task_completed') / 10,
    ),
    Achievement(
      id: 'hundred_tasks',
      icon: Icons.rocket_launch_rounded,
      title: (l10n) => l10n.gamificationHundredTasks,
      text: (l10n) => l10n.gamificationHundredTasksText,
      progress: (state) => state.countOf('task_completed') / 100,
    ),
    Achievement(
      id: 'streak_3',
      icon: Icons.local_fire_department_outlined,
      title: (l10n) => l10n.gamificationStreakThree,
      text: (l10n) => l10n.gamificationStreakThreeText,
      progress: (state) => state.bestStreak / 3,
    ),
    Achievement(
      id: 'streak_7',
      icon: Icons.local_fire_department_rounded,
      title: (l10n) => l10n.gamificationStreakWeek,
      text: (l10n) => l10n.gamificationStreakWeekText,
      progress: (state) => state.bestStreak / 7,
    ),
    Achievement(
      id: 'level_5',
      icon: Icons.military_tech_rounded,
      title: (l10n) => l10n.gamificationLevelFive,
      text: (l10n) => l10n.gamificationLevelFiveText,
      progress: (state) => state.level / 5,
    ),
  ];
}

/// Something the user can reach once.
@immutable
final class Achievement {
  const Achievement({
    required this.id,
    required this.icon,
    required this.title,
    required this.text,
    required this.progress,
  });

  final String id;
  final IconData icon;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) text;

  /// 1 or more means it is reached.
  final double Function(GameState state) progress;

  bool isReached(GameState state) => progress(state) >= 1;
}
