import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/data.dart' show outboxProvider;
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/tasks/controller/tasks_controller.dart';
import 'package:template_flutter/features/tasks/data/tasks_repository.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('dark mode is two taps away', (tester) async {
    tester.useScreen(phone);
    final app = startedApp();
    await app.open(tester, path: Routes.settings);
    await tester.tap(find.text('Appearance'));
    await tester.wait();
    await tester.tap(find.text('Dark'));
    await tester.wait();
    expect(app.container.read(themeProvider).mode, ThemeMode.dark);
    expect(tester.element(find.text('Appearance')).isDark, isTrue);
    await tester.closeApp();
  });

  testWidgets('delete all data asks first', (tester) async {
    tester.useScreen(phone);
    final app = startedApp();
    await app
        .read(taskActionsProvider)
        .add(TaskActions.blank().copyWith(title: 'Milk'));
    await app.open(tester, path: Routes.settings);
    // Waiting for a stream needs real time.
    Future<int?> count() => tester.runAsync(
      () async =>
          (await app.read(tasksRepositoryProvider).watchAll().first).length,
    );

    final row = find.text('Delete all data');
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.wait();
    await tester.tap(row);
    await tester.wait();
    await tester.tap(find.text('Cancel'));
    await tester.wait();
    expect(await count(), 1);

    await tester.tap(row);
    await tester.wait();
    await tester.tap(find.text('Delete'));
    // As long as the slowest feature may take to clean up.
    await tester.wait(const Duration(seconds: 3));
    expect(find.text('All data was deleted.'), findsOneWidget);
    expect(await count(), 0);
    await tester.closeApp();
  });

  testWidgets('a refused change can be given up', (tester) async {
    tester.useScreen(phone);
    final app = startedApp(
      server: FakeServer((_) => (200, {'data': <Object>[]})),
      config: const AppConfig(apiUrl: TestApp.url),
    );
    final outbox = app.read(outboxProvider);
    await app
        .read(taskActionsProvider)
        .add(TaskActions.blank().copyWith(title: 'Milk'));
    final entry = await outbox.next({'tasks'});
    await outbox.refuse(
      entry!,
      const Failure(FailureType.validation, serverMessage: 'Too many tasks.'),
    );
    await app.open(tester, path: Routes.settings);
    final row = find.text('1 change was not accepted');
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.wait();
    await tester.tap(row);
    await tester.wait();
    expect(find.text('Too many tasks.'), findsOneWidget);
    await tester.tap(find.text('Give up'));
    await tester.wait();
    expect(find.text('Too many tasks.'), findsNothing);
    await tester.closeApp();
  });

  for (final (environment, isVisible) in [
    (AppEnvironment.dev, true),
    (AppEnvironment.prod, false),
  ]) {
    testWidgets('developer pages in ${environment.name}', (tester) async {
      tester.useScreen(phone);
      final app = startedApp(config: AppConfig(environment: environment));
      await app.open(tester, path: Routes.developer);
      expect(
        find.text('This build'),
        isVisible ? findsOneWidget : findsNothing,
      );
      app.read(routerProvider).go(Routes.showcase);
      await tester.wait();
      expect(find.text('Showcase'), isVisible ? findsOneWidget : findsNothing);
      await tester.closeApp();
    });
  }
}
