import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/brand.dart';
import 'package:template_flutter/core/routing/app_router.dart';
import 'package:template_flutter/core/theme/app_theme.dart';
import 'package:template_flutter/core/ui.dart';

import 'test_app.dart';

/// The size of a normal phone. The default of Flutter is a wide screen.
const Size phone = Size(375, 812);
const Size tablet = Size(1024, 768);

extension AppTester on WidgetTester {
  void useScreen(Size size) {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  }

  /// Shows one widget with theme, texts and providers, but without the pages of
  /// the app.
  Future<TestApp> show(
    Widget widget, {
    TestApp? app,
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    useScreen(phone);
    final testApp = app ?? TestApp();
    await pumpWidget(
      UncontrolledProviderScope(
        container: testApp.container,
        child: ScaleScope(
          designSize: phone,
          builder: (context) => MaterialApp(
            navigatorKey: testApp.read(rootNavigatorKeyProvider),
            theme: AppTheme.build(appThemes.first, brightness),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery.withClampedTextScaling(
              minScaleFactor: textScale,
              child: Scaffold(body: Center(child: widget)),
            ),
          ),
        ),
      ),
    );
    await pump();
    return testApp;
  }

  /// Removes the app and lets messages and other timers run out. Flutter does
  /// not want a timer to be left at the end of a test.
  Future<void> closeApp() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 30));
  }

  /// Waits until something appears, at most 10 seconds.
  Future<void> waitFor(Finder finder) async {
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await pump(const Duration(milliseconds: 250));
    }
    expect(finder, findsOneWidget);
  }

  /// Lets animations and loading finish, also when something moves forever.
  Future<void> wait([Duration time = const Duration(seconds: 1)]) async {
    // Twice, because one thing often starts the next: a request ends, then the
    // page changes.
    for (var i = 0; i < 2; i++) {
      await pump();
      await pump(time);
    }
    await pump();
  }
}
