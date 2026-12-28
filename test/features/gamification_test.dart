import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/gamification/controller/celebrations.dart';
import 'package:template_flutter/features/gamification/controller/game_controller.dart';
import 'package:template_flutter/features/gamification/data/activity_repository.dart';
import 'package:template_flutter/features/gamification/model/game_rules.dart';

import '../helpers/pump.dart';
import '../helpers/started_app.dart';

void main() {
  final today = DateTime(2026, 5, 6); // a Wednesday

  GameState stateOf(Map<int, int> pointsByDaysAgo, {int done = 0}) =>
      GameState.of(
        pointsByDay: {
          for (final MapEntry(:key, :value) in pointsByDaysAgo.entries)
            today.plusDays(-key).isoDay: value,
        },
        counts: {'task_completed': done},
        today: today,
      );

  test('levels need more and more points', () {
    expect(stateOf({}).level, 1);
    expect(stateOf({0: 99}).level, 1);
    expect(stateOf({0: 100}).level, 2);
    expect(stateOf({0: 299}).level, 2);
    expect(stateOf({0: 300}).level, 3);
    expect(stateOf({0: 200}).levelProgress, 0.5);
    expect(stateOf({0: 200}).pointsToNextLevel, 100);
  });

  test('a streak ends after a whole day without points', () {
    expect(stateOf({}).streak, 0);
    expect(stateOf({0: 5, 1: 5, 2: 5}).streak, 3);
    expect(stateOf({1: 5, 2: 5}).streak, 2, reason: 'today is not over');
    expect(stateOf({2: 5, 3: 5}).streak, 0);
    final state = stateOf({0: 5, 5: 5, 6: 5, 7: 5, 8: 5});
    expect((state.streak, state.bestStreak), (1, 4));
  });

  test('the week starts on Monday', () {
    expect(stateOf({0: 5, 1: 5, 3: 5}).week, [
      false, true, true, false, false, false, false, //
    ]);
  });

  test('only news is celebrated', () {
    final before = stateOf({0: 20});
    final after = stateOf({0: 110}, done: 1);
    final news = CelebrationsController.compare(before, after);
    expect(news.whereType<LevelReached>().single.level, 2);
    expect(news.whereType<GoalReached>(), hasLength(1));
    expect(
      news.whereType<AchievementReached>().single.achievement.id,
      'first_task',
    );
    expect(CelebrationsController.compare(after, after), isEmpty);
  });

  test('the same thing never counts twice', () async {
    final app = startedApp();
    final activities = app.read(activityRepositoryProvider);
    const done = AppEvent('task_completed', {'id': '1'});
    await activities.record(done);
    await activities.record(done);
    await activities.record(const AppEvent('something_else'));
    var data = await activities.watch().first;
    expect(data.counts, {'task_completed': 1});
    expect(
      data.pointsByDay[clock.now().isoDay],
      GameRules.points['task_completed'],
    );
    await activities.record(const AppEvent('task_reopened', {'id': '1'}));
    data = await activities.watch().first;
    expect(data.pointsByDay, isEmpty);
  });

  testWidgets('a celebration appears above the page and goes away', (
    tester,
  ) async {
    tester.useScreen(phone);
    final app = startedApp();
    await app.open(tester, path: Routes.progress);
    expect(find.text('0 points'), findsOneWidget);
    expect(find.text('No streak yet'), findsOneWidget);

    await app
        .read(activityRepositoryProvider)
        .record(const AppEvent('task_completed', {'id': '1'}));
    await tester.wait(const Duration(milliseconds: 500));
    expect(find.byType(Confetti), findsOneWidget);
    expect(find.text('New achievement'), findsOneWidget);
    expect(find.text('1 day in a row'), findsOneWidget);
    await tester.wait(const Duration(seconds: 5));
    expect(find.byType(Confetti), findsNothing);
    await tester.closeApp();
  });
}
