import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/features.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/ui.dart';

import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('a new user sees the first pages once', (tester) async {
    tester.useScreen(phone);
    final app = TestApp();
    await app.open(tester);
    await tester.wait();
    expect(find.text('Works everywhere'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.wait();
    await tester.tap(find.text('Next'));
    await tester.wait();
    await tester.tap(find.text('Get started'));
    await tester.wait();
    expect(find.text('Due today'), findsOneWidget);
    await tester.closeApp();

    final again = TestApp(store: app.store);
    await again.open(tester);
    await tester.wait();
    expect(find.text('Due today'), findsOneWidget);
    await tester.closeApp();
  });

  // Every page in every look. An overflow or a missing text fails the test.
  final pages = [
    Routes.home,
    Routes.tasks,
    Routes.newTask,
    Routes.progress,
    Routes.settings,
    Routes.showcase,
    Routes.developer,
    Routes.welcome,
    Routes.login,
    Routes.register,
    Routes.forgotPassword,
    '/nowhere',
  ];
  for (final (name, size, mode, textScale) in [
    ('a phone', phone, ThemeMode.light, 1.0),
    ('a small dark phone', const Size(320, 568), ThemeMode.dark, 1.0),
    ('big text', phone, ThemeMode.dark, 1.6),
    ('a tablet', tablet, ThemeMode.light, 1.0),
  ]) {
    testWidgets('every page fits on $name', (tester) async {
      tester
        ..useScreen(size)
        ..platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = startedApp();
      await app.container.read(themeProvider.notifier).setMode(mode);
      await app.open(tester);
      for (final page in pages) {
        app.read(routerProvider).go(page);
        await tester.wait();
        expect(tester.takeException(), isNull, reason: page);
        final list = find.byType(Scrollable);
        if (list.evaluate().isEmpty) continue;
        await tester.drag(
          list.first,
          const Offset(0, -2000),
          warnIfMissed: false,
        );
        await tester.wait();
        expect(tester.takeException(), isNull, reason: '$page, further down');
      }
      await tester.closeApp();
    });
  }

  testWidgets('the app also works without any feature', (tester) async {
    tester.useScreen(phone);
    await TestApp(features: const []).open(tester);
    expect(find.text('This page does not exist'), findsOneWidget);
    await tester.closeApp();
  });

  for (final feature in appFeatures) {
    testWidgets('the app starts without ${feature.name}', (tester) async {
      tester.useScreen(phone);
      final app = TestApp(
        features: [
          for (final other in appFeatures)
            if (other != feature) other,
        ],
        store: startedApp().store,
      );
      await app.open(tester);
      await tester.wait();
      expect(tester.takeException(), isNull);
      await tester.closeApp();
    });
  }
}
