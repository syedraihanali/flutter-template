import 'dart:math';

import '../../../core/core.dart';
import 'game_rules.dart';

/// Where the user stands. Everything is calculated from the list of
/// activities, so a new rule also counts for what happened before.
@immutable
final class GameState {
  const GameState({
    required this.points,
    required this.pointsToday,
    required this.goal,
    required this.level,
    required this.streak,
    required this.bestStreak,
    required this.week,
    required this.counts,
  });

  /// [pointsByDay] has a key such as `2026-05-01` for every active day,
  /// [counts] says how often each event happened.
  factory GameState.of({
    required Map<String, int> pointsByDay,
    required Map<String, int> counts,
    required DateTime today,
    int goal = GameRules.defaultGoal,
  }) {
    final points = pointsByDay.values.sum;
    var level = 1;
    while (points >= GameRules.startOf(level + 1)) {
      level++;
    }

    bool isActive(DateTime day) => pointsByDay.containsKey(day.isoDay);
    // A day without points only ends the streak when it is over.
    var streak = 0;
    var day = isActive(today) ? today : today.plusDays(-1);
    while (isActive(day)) {
      streak++;
      day = day.plusDays(-1);
    }

    final monday = today.weekStart();
    return GameState(
      points: points,
      pointsToday: pointsByDay[today.isoDay] ?? 0,
      goal: goal,
      level: level,
      streak: streak,
      bestStreak: _longestStreak(pointsByDay.keys),
      week: [for (var i = 0; i < 7; i++) isActive(monday.plusDays(i))],
      counts: counts,
    );
  }

  final int points;
  final int pointsToday;

  /// How many points the user wants to get every day.
  final int goal;
  final int level;

  /// Active days without a break, up to today.
  final int streak;
  final int bestStreak;

  /// Monday to Sunday: whether the user was active.
  final List<bool> week;
  final Map<String, int> counts;

  int countOf(String event) => counts[event] ?? 0;

  /// How much of the current level is done, from 0 to 1.
  double get levelProgress =>
      points.progress(GameRules.startOf(level), GameRules.startOf(level + 1));

  int get pointsToNextLevel => GameRules.startOf(level + 1) - points;
  double get goalProgress => pointsToday.progress(0, goal);
  bool get isGoalReached => pointsToday >= goal;

  static int _longestStreak(Iterable<String> days) {
    var longest = 0;
    var current = 0;
    DateTime? last;
    for (final day in days.map(DateTime.parse).toList()..sort()) {
      current = last != null && day.daysFrom(last) == 1 ? current + 1 : 1;
      longest = max(longest, current);
      last = day;
    }
    return longest;
  }
}
