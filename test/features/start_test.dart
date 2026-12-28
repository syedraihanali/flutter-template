import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/features.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/ui.dart';

import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

void main() {
  // Every page of every feature in every look, new ones too. An overflow or a
  // missing text fails the test.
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
      final pages = pagesOf(app.read(routerProvider));
      expect(pages, contains(Routes.home));
      for (final page in [...pages, '/nowhere']) {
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
