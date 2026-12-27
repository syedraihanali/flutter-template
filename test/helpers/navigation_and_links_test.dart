import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_flutter/helpers/all_routes.dart';
import 'package:template_flutter/helpers/loading_helper.dart';
import 'package:template_flutter/helpers/navigation_service.dart';
import 'package:template_flutter/helpers/session.dart';
import 'package:template_flutter/helpers/url_lunch.dart';
import 'package:template_flutter/main.dart';
import 'package:template_flutter/welcome_screen.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'test_helpers.dart';

class _Launcher extends UrlLauncherPlatform {
  @override
  LinkDelegate? get linkDelegate => null;

  final List<String> opened = [];
  Object? answer = true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    if (answer is! bool) throw answer!;
    return answer! as bool;
  }
}

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());

  final Widget first = testableWidget(const Scaffold(body: Text('First')));

  testWidgets('a route without a case shows a page, not a crash',
      (tester) async {
    await tester.pumpWidget(first);
    NavigationService.navigateTo('/typo');
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
  });

  testWidgets('goBack on the last screen does nothing', (tester) async {
    await tester.pumpWidget(first);
    expect(NavigationService.canGoBack, isFalse);
    NavigationService.goBack();
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
  });

  test('routes keep their name and arguments on both platforms', () {
    for (final TargetPlatform platform in [
      TargetPlatform.iOS,
      TargetPlatform.android
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      const RouteSettings settings =
          RouteSettings(name: Routes.exampleScreen, arguments: {'id': 1});
      expect(RouteGenerator.generateRoute(settings)!.settings, settings);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the loader keeps the type and closes itself', (tester) async {
    await tester.pumpWidget(first);
    final Future<int> result =
        Future.delayed(const Duration(milliseconds: 50), () => 7)
            .waitingForFutureWithoutBg();
    await tester.pump();
    expect(NavigationService.canGoBack, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(await result, 7);
    expect(NavigationService.canGoBack, isFalse);
  });

  testWidgets('links open, or say that they cannot', (tester) async {
    await tester.pumpWidget(first);
    final _Launcher launcher = _Launcher();
    UrlLauncherPlatform.instance = launcher;

    expect(await urlLunch('www.acme.com'), isTrue);
    expect(await urlLunch('mailto:info@acme.com'), isTrue);
    expect(launcher.opened, ['https://www.acme.com', 'mailto:info@acme.com']);

    for (final (String url, Object answer) in [
      ('tel:1', false),
      ('tel:1', PlatformException(code: 'no app')),
      ('http://[broken', true),
      ('', true),
    ]) {
      launcher.answer = answer;
      expect(await urlLunch(url), isFalse, reason: url);
    }
    await tester.pump();
    expect(find.text('This link could not be opened.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('dark status bar icons on a screen without an app bar',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);
  });

  testWidgets('after login the first screen opens again, alone',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    NavigationService.navigateTo('/login');
    await tester.pumpAndSettle();
    Session.save(accessToken: 'a');
    NavigationService.navigateToUntilReplacement(Routes.firstScreen);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(NavigationService.canGoBack, isFalse);
    Session.logout();
    // Let the storage finish: it was started outside the clock of the test.
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(seconds: 6));
  });
}
