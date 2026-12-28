import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/features.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/data.dart'
    show
        OutboxAction,
        OutboxEntry,
        PullResult,
        SyncHandler,
        outboxProvider,
        responseCacheProvider;
import 'package:template_flutter/core/ui.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

/// A feature with something to sync, so this test needs none of the app.
final class _Notes extends AppFeature implements SyncHandler {
  const _Notes();

  @override
  String get name => 'notes';

  @override
  List<SyncHandler> syncHandlers(Ref ref) => [this];

  @override
  String get collection => 'notes';

  @override
  Future<void> push(OutboxEntry entry) async {}

  @override
  Future<PullResult> pull(String? cursor) async => const PullResult();
}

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
    final cache = app.read(responseCacheProvider);
    await cache.write('orders', {'data': <Object>[]});
    await app.open(tester, path: Routes.settings);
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
    expect(await cache.read('orders'), isNotNull);

    await tester.tap(row);
    await tester.wait();
    await tester.tap(find.text('Delete'));
    await tester.waitFor(find.text('All data was deleted.'));
    expect(await cache.read('orders'), isNull);
    await tester.closeApp();
  });

  testWidgets('a refused change can be given up', (tester) async {
    tester.useScreen(phone);
    final app = startedApp(
      server: FakeServer((_) => (200, {'data': <Object>[]})),
      config: const AppConfig(apiUrl: TestApp.url),
      features: [...appFeatures, const _Notes()],
    );
    final outbox = app.read(outboxProvider);
    await outbox.add('notes', '1', OutboxAction.create, {'title': 'Milk'});
    final entry = await outbox.next({'notes'});
    await outbox.refuse(
      entry!,
      const Failure(FailureType.validation, serverMessage: 'Too many notes.'),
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
    expect(find.text('Too many notes.'), findsOneWidget);
    await tester.tap(find.text('Give up'));
    await tester.wait();
    expect(find.text('Too many notes.'), findsNothing);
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
      await tester.closeApp();
    });
  }
}
