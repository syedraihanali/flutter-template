import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/data.dart' show Value, outboxProvider;
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/tasks/controller/task_reminders.dart';
import 'package:template_flutter/features/tasks/controller/tasks_controller.dart';
import 'package:template_flutter/features/tasks/data/tasks_repository.dart';
import 'package:template_flutter/features/tasks/model/task_priority.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

void main() {
  Task task(String title, {DateTime? due}) =>
      TaskActions.blank().copyWith(title: title, dueAt: Value(due?.toUtc()));

  Future<List<String>> open(TestApp app) async => [
    for (final task in await app.read(tasksRepositoryProvider).watchAll().first)
      task.title,
  ];

  group('on the device', () {
    test('the most urgent task is first, without a date it is last', () async {
      final app = startedApp();
      final actions = app.read(taskActionsProvider);
      final now = clock.now();
      await actions.add(task('No date'));
      await actions.add(task('Next week', due: now.plusDays(7)));
      await actions.add(task('Tomorrow', due: now.plusDays(1)));
      expect(await open(app), ['Tomorrow', 'Next week', 'No date']);

      final repository = app.read(tasksRepositoryProvider);
      final found = await repository.watchAll(search: 'week').first;
      expect(found.single.title, 'Next week');
      final due = await repository.watchDueBefore(now.plusDays(2)).first;
      expect(due.single.title, 'Tomorrow');
    });

    test('done, open again, deleted and restored', () async {
      final app = startedApp();
      final actions = app.read(taskActionsProvider);
      final repository = app.read(tasksRepositoryProvider);
      final milk = task('Milk');
      await actions.add(milk);
      await actions.setDone(milk, isDone: true);
      expect(await open(app), isEmpty);

      final done = (await repository.find(milk.id))!;
      expect(done.doneAt, isNotNull);
      await actions.setDone(done, isDone: false);
      expect((await repository.find(milk.id))!.doneAt, isNull);

      await actions.remove(milk);
      expect(await open(app), isEmpty);
      await actions.restore(milk);
      expect(await open(app), ['Milk']);
    });

    test('a repeated task moves to the next time', () async {
      final app = startedApp();
      final actions = app.read(taskActionsProvider);
      final due = clock.now().at(23, 59);
      final water = task(
        'Water',
        due: due,
      ).copyWith(repeat: NotificationRepeat.daily);
      await actions.add(water);
      await actions.setDone(water, isDone: true);
      final next = await app.read(tasksRepositoryProvider).find(water.id);
      expect(next!.doneAt, isNull);
      expect(next.dueAt!.toLocal(), due.plusDays(1));
    });

    test('the phone always knows the right reminders', () async {
      final app = startedApp()..read(taskRemindersProvider);
      final actions = app.read(taskActionsProvider);
      final reminders = app.notifications.scheduled;
      final tomorrow = clock.now().plusDays(1);
      final call = task('Call', due: tomorrow).copyWith(hasReminder: true);
      final id = 'task-${call.id}';
      await actions.add(call);
      await actions.add(task('Quiet', due: tomorrow));
      await eventually(() => reminders.length == 1);
      expect(reminders[id]!.notification.title, 'Call');
      expect(reminders[id]!.notification.link, Routes.task(call.id));

      final later = clock.now().plusDays(3);
      await actions.save(call.copyWith(dueAt: Value(later.toUtc())));
      await eventually(() => reminders[id]!.time.toLocal().isSameDay(later));
      await actions.setDone(call, isDone: true);
      await eventually(() => reminders.isEmpty);
    });
  });

  group('with a server', () {
    test('a change only sends what is different', () async {
      final app = startedApp(server: FakeServer());
      final actions = app.read(taskActionsProvider);
      final milk = task('Milk');
      await actions.add(milk);
      final outbox = app.read(outboxProvider);
      final created = await outbox.next({'tasks'});
      expect(created!.body['title'], 'Milk');
      expect(created.body['priority'], 'normal');
      await outbox.remove(created);

      await actions.save(milk.copyWith(priority: TaskPriority.high));
      final updated = await outbox.next({'tasks'});
      expect(updated!.body.keys, unorderedEquals(['priority', 'updated_at']));
    });

    test('tasks go up and down', () async {
      final remote = task('From the office').copyWith(note: 'Remote');
      final server = FakeServer((request) {
        if (request.method != 'GET') return (201, <String, Object>{});
        if (request.path != '/tasks') return (200, {'data': <Object>[]});
        return (
          200,
          {
            'data': [
              {'id': remote.id, ...TasksRepository.toJson(remote)},
            ],
            'server_time': '2026-01-01T00:00:00Z',
          },
        );
      });
      final app = startedApp(server: server);
      await app.container
          .read(sessionProvider.notifier)
          .signIn(const AuthTokens(accessToken: 'a', userId: '1'));
      await app.read(taskActionsProvider).add(task('Milk'));
      expect(await app.container.read(syncProvider.notifier).sync(), isTrue);
      expect(server.log, contains('POST /tasks'));
      expect(await open(app), unorderedEquals(['Milk', 'From the office']));
    });

    test('every field survives the way to the server and back', () {
      final full = task('Full', due: DateTime(2026, 5, 1, 9)).copyWith(
        note: 'Note',
        priority: TaskPriority.high,
        hasReminder: true,
        repeat: NotificationRepeat.weekly,
        doneAt: Value(DateTime.utc(2026, 5, 2)),
      );
      final json = {'id': full.id, ...TasksRepository.toJson(full)};
      expect(TasksRepository.fromJson(json), full);
    });
  });

  group('pages', () {
    testWidgets('add, change, check and delete a task', (tester) async {
      tester.useScreen(phone);
      final app = startedApp();
      await app.open(tester, path: Routes.tasks);
      expect(find.text('No tasks yet'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.wait();
      await tester.tap(find.text('Save'));
      await tester.wait();
      expect(find.text('Please fill this in.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, 'Buy milk');
      await tester.tap(find.text('Save'));
      await tester.wait();
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      await tester.tap(find.text('Buy milk'));
      await tester.wait();
      await tester.enterText(find.byType(EditableText).first, 'Buy bread');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.wait();
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tester.tap(find.text('Stay'));
      await tester.wait();
      await tester.tap(find.text('Save'));
      await tester.wait();
      expect(find.text('Buy bread'), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      await tester.wait();
      expect(find.text('Buy bread'), findsNothing);
      await tester.tap(find.text('Done'));
      await tester.wait();
      expect(find.text('Buy bread'), findsOneWidget);

      await tester.drag(find.text('Buy bread'), const Offset(-400, 0));
      await tester.wait();
      expect(find.text('Task deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.wait();
      expect(find.text('Buy bread'), findsOneWidget);
      await tester.closeApp();
    });

    testWidgets('a reminder of a deleted task says so', (tester) async {
      tester.useScreen(phone);
      await startedApp().open(tester, path: Routes.task('gone'));
      expect(find.text('This task was deleted.'), findsOneWidget);
      await tester.closeApp();
    });

    testWidgets('without permission there is no reminder', (tester) async {
      tester.useScreen(phone);
      final app = startedApp();
      app.notifications.isPermitted = false;
      await app
          .read(taskActionsProvider)
          .add(task('Call', due: clock.now().plusDays(1)));
      await app.open(tester, path: Routes.tasks);
      await tester.tap(find.text('Call'));
      await tester.wait();
      await tester.tap(find.byType(Switch));
      await tester.wait();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      expect(
        find.text('Notifications are switched off for this app.'),
        findsOneWidget,
      );
      await tester.closeApp();
    });
  });
}
