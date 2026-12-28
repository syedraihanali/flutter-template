import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/bootstrap.dart';
import 'package:template_flutter/core/screens/update_required_screen.dart';
import 'package:template_flutter/core/ui.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/test_app.dart';

final _count = NotifierProvider<_Count, int>(_Count.new);

class _Count extends Notifier<int> {
  @override
  int build() => 0;

  void set(int value) => state = value;
}

class _ShopFeature extends AppFeature {
  const _ShopFeature();

  @override
  String get name => 'shop';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: '/shop',
      label: (_) => 'Shop',
      icon: Icons.store_outlined,
      builder: (_, _) => const Text('Shop page'),
      routes: [appRoute('item/:id', (s) => Text('Item ${s.pathParameters}'))],
    ),
    AppTab(
      path: '/cart',
      label: (_) => 'Cart',
      icon: Icons.shopping_cart_outlined,
      badge: _count,
      builder: (_, _) => const Text('Cart page'),
    ),
  ];

  @override
  List<RouteBase> get routes => [
    for (final transition in AppTransition.values)
      appRoute(
        '/${transition.name}',
        (_) => Text('Page ${transition.name}'),
        transition: transition,
      ),
    appRoute('/admin', (_) => const Text('Admin page')),
  ];

  @override
  String? redirect(Ref ref, GoRouterState state) =>
      state.uri.path == '/admin' && !ref.read(sessionProvider).isLoggedIn
      ? '/shop'
      : null;

  @override
  Widget wrapApp(Widget child) => Column(
    children: [
      const Text('Above everything', textDirection: TextDirection.ltr),
      Expanded(child: child),
    ],
  );
}

/// Two tabs with the same button, as in most apps.
class _ButtonsFeature extends AppFeature {
  const _ButtonsFeature();

  @override
  String get name => 'buttons';

  @override
  List<AppTab> get tabs => [
    for (final path in ['/a', '/b'])
      AppTab(
        path: path,
        label: (_) => 'Tab $path',
        icon: Icons.add,
        builder: (_, _) => Scaffold(
          floatingActionButton: FloatingActionButton(onPressed: () {}),
        ),
      ),
  ];

  @override
  List<RouteBase> get routes => [appRoute('/page', (_) => const Text('Page'))];
}

void main() {
  const features = [_ShopFeature()];

  testWidgets('starts with the first tab and changes tabs', (tester) async {
    tester.useScreen(phone);
    final app = TestApp(features: features);
    await app.open(tester);
    expect(find.text('Shop page'), findsOneWidget);
    expect(find.text('Above everything'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(Banner), findsNothing);

    await tester.tap(find.text('Cart'));
    await tester.wait();
    expect(find.text('Cart page'), findsOneWidget);

    app.container.read(_count.notifier).set(120);
    await tester.pump();
    expect(find.text('99+'), findsWidgets);
  });

  testWidgets('two tabs may have a floating button', (tester) async {
    tester.useScreen(phone);
    final app = TestApp(features: const [_ButtonsFeature()]);
    await app.open(tester, path: '/a');
    for (final path in ['/b', '/page', '/a']) {
      app.read(routerProvider).go(path);
      await tester.wait();
      expect(tester.takeException(), isNull, reason: path);
    }
  });

  testWidgets('back goes to the first tab before it leaves the app', (
    tester,
  ) async {
    tester.useScreen(phone);
    await TestApp(features: features).open(tester, path: '/cart');
    expect(find.text('Cart page'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.wait();
    expect(find.text('Shop page'), findsOneWidget);
  });

  testWidgets('a wide screen has the navigation at the side', (tester) async {
    tester.useScreen(tablet);
    await TestApp(features: features).open(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('every transition opens its page', (tester) async {
    tester.useScreen(phone);
    final app = TestApp(features: features);
    await app.open(tester);
    for (final transition in AppTransition.values) {
      app.read(routerProvider).go('/${transition.name}');
      await tester.wait();
      expect(find.text('Page ${transition.name}'), findsOneWidget);
    }
  });

  testWidgets('a page inside of a tab keeps the navigation', (tester) async {
    tester.useScreen(phone);
    await TestApp(features: features).open(tester, path: '/shop/item/7');
    expect(find.text('Item {id: 7}'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('an unknown address shows a way back', (tester) async {
    tester.useScreen(phone);
    await TestApp(features: features).open(tester, path: '/nowhere');
    expect(find.text('This page does not exist'), findsOneWidget);
    await tester.tap(find.text('Go to the start page'));
    await tester.wait();
    expect(find.text('Shop page'), findsOneWidget);
  });

  testWidgets('a feature decides who may open its page', (tester) async {
    tester.useScreen(phone);
    final app = TestApp(features: features);
    await app.open(tester, path: '/admin');
    expect(find.text('Admin page'), findsNothing);

    await app.container
        .read(sessionProvider.notifier)
        .signIn(const AuthTokens(accessToken: 'abc', userId: '1'));
    app.read(routerProvider).go('/admin');
    await tester.wait();
    expect(find.text('Admin page'), findsOneWidget);
    // The redirect runs again by itself.
    await app.container.read(sessionProvider.notifier).logout();
    await tester.wait();
    expect(find.text('Admin page'), findsNothing);
  });

  testWidgets('a server that refuses this version stops the app', (
    tester,
  ) async {
    tester.useScreen(phone);
    final app = TestApp(
      features: features,
      server: FakeServer((_) => (426, <String, Object>{})),
    );
    await app.open(tester);
    expect(find.byType(Banner), findsOneWidget); // a test server
    // Requests need real time, a widget test stands still without it.
    await tester.runAsync(
      () => expectLater(
        app.read(apiClientProvider).get('/anything'),
        throwsA(isA<Failure>()),
      ),
    );
    await tester.wait();
    expect(find.byType(UpdateRequiredScreen), findsOneWidget);
  });

  testWidgets('only good links from outside are opened', (tester) async {
    tester.useScreen(phone);
    final app = TestApp(features: features);
    await app.open(tester);
    final open = Provider(
      (ref) =>
          (String? link) => openLink(ref, link),
    );
    for (final link in [null, '', 'javascript:alert(1)', 'https://a.b', '::']) {
      app.read(open)(link);
      await tester.wait();
      expect(find.text('Shop page'), findsOneWidget, reason: link);
    }
    app.read(open)('https://example.com/shop/item/3?from=mail');
    await tester.wait();
    expect(find.text('Item {id: 3}'), findsOneWidget);
  });

  testWidgets('dark mode changes the running app and is remembered', (
    tester,
  ) async {
    tester.useScreen(phone);
    final app = TestApp(features: features);
    await app.open(tester);
    final page = tester.element(find.text('Shop page'));
    expect(page.isDark, isFalse);
    final light = page.colors;

    await app.container.read(themeProvider.notifier).setMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(page.isDark, isTrue);
    expect(page.colors.background, isNot(light.background));
    expect(page.colors.text.contrastWith(page.colors.background), isNot(1));
    final style = tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
        )
        .value;
    expect(style.statusBarIconBrightness, Brightness.light);

    final restarted = TestApp(features: features, store: app.store);
    expect(restarted.container.read(themeProvider).mode, ThemeMode.dark);
  });

  testWidgets('sizes follow the screen when it changes', (tester) async {
    tester.useScreen(phone);
    await tester.pumpWidget(
      ScaleScope(designSize: phone, builder: (_) => const _HundredWide()),
    );
    expect(tester.getSize(find.byType(ColoredBox)).width, 100);
    tester.view.physicalSize = const Size(412.5, 900);
    await tester.pump();
    expect(
      tester.getSize(find.byType(ColoredBox)).width,
      moreOrLessEquals(110),
    );
    tester.view.physicalSize = tablet;
    await tester.pump();
    expect(tester.getSize(find.byType(ColoredBox)).width, 125);
  });

  test('a startup step may fail or hang, except a required one', () async {
    var hasRun = false;
    await runStartupStep(StartupStep('ok', () async => hasRun = true));
    expect(hasRun, isTrue);
    await runStartupStep(
      StartupStep('broken', () async => throw Exception('no')),
    );
    await runStartupStep(
      StartupStep(
        'slow',
        () => Future<void>.delayed(const Duration(minutes: 1)),
        timeout: const Duration(milliseconds: 1),
      ),
    );
    await expectLater(
      runStartupStep(
        StartupStep(
          'needed',
          () async => throw Exception('no'),
          isRequired: true,
        ),
      ),
      throwsException,
    );
  });

  test('settings of the build', () {
    const config = AppConfig(flags: {'chat'});
    expect(config.hasServer, isFalse);
    expect(config.isOn('chat'), isTrue);
    expect(config.isOn('shop'), isFalse);
    expect(AppConfig.fromEnvironment().environment, AppEnvironment.dev);
    expect(AppConfig.fromEnvironment().requiresLogin, isFalse);
  });
}

class _HundredWide extends StatelessWidget {
  const _HundredWide();

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 100.w,
      height: 10,
      child: const ColoredBox(color: Color(0xFF000000)),
    ),
  );
}
