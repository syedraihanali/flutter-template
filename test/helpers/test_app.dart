import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/api_settings.dart';
import 'package:template_flutter/app/app_info.dart';
import 'package:template_flutter/app/brand.dart';
import 'package:template_flutter/app/database.dart';
import 'package:template_flutter/app/features.dart';
import 'package:template_flutter/core/app.dart';
import 'package:template_flutter/core/app_setup.dart';
import 'package:template_flutter/core/bootstrap.dart';
import 'package:template_flutter/core/config/app_config.dart';
import 'package:template_flutter/core/config/app_version.dart';
import 'package:template_flutter/core/feature/app_feature.dart';
import 'package:template_flutter/core/network/api_client.dart';
import 'package:template_flutter/core/network/connectivity.dart';
import 'package:template_flutter/core/notifications/notifications.dart';
import 'package:template_flutter/core/routing/app_router.dart';
import 'package:template_flutter/core/storage/key_value_store.dart';
import 'package:template_flutter/core/storage/secret_store.dart';

import 'fake_server.dart';

/// The whole app in memory: real providers, a fake server, and a database and
/// settings that are empty for every test.
///
/// ```dart
/// final app = TestApp();
/// await app.read(tasksRepositoryProvider).add('Buy milk');
/// ```
///
/// In a widget test show it with [open].
final class TestApp {
  TestApp({
    FakeServer? server,
    AppConfig? config,
    List<AppFeature> features = appFeatures,
    List<Override> overrides = const [],
    MemoryKeyValueStore? store,
    MemorySecretStore? secrets,
  }) : server = server ?? FakeServer(),
       store = store ?? MemoryKeyValueStore(),
       secrets = secrets ?? MemorySecretStore() {
    TestWidgetsFlutterBinding.ensureInitialized();
    container = createContainer(
      AppSetup(
        info: appInfo,
        config: config ?? AppConfig(apiUrl: server == null ? '' : url),
        api: apiSettings,
        themes: appThemes,
        features: features,
        openDatabase: memoryDatabase,
      ),
      overrides: [
        httpAdapterProvider.overrideWithValue(this.server),
        secretStoreProvider.overrideWithValue(this.secrets),
        connectionChangesProvider.overrideWithValue(connection.stream),
        notificationsProvider.overrideWithValue(notifications),
        ...overrides,
      ],
      store: this.store,
      version: const AppVersion(name: '1.2.3', build: 4, packageId: 'test.app'),
    );
    addTearDown(container.dispose);
    addTearDown(connection.close);
  }

  static const String url = 'https://api.test';

  final FakeServer server;
  final MemoryKeyValueStore store;
  final MemorySecretStore secrets;
  final MemoryNotifications notifications = MemoryNotifications();

  /// Add false to lose the connection and true to get it back.
  final StreamController<bool> connection = StreamController.broadcast();

  late final ProviderContainer container;

  T read<T>(Provider<T> provider) => container.read(provider);

  /// Starts what the features do in the background, `AppFeature.onStart`.
  Future<void> start() => container.read(afterStartProvider);

  /// Shows the app, starting with the page at [path].
  Future<void> open(WidgetTester tester, {String? path}) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.pump();
    if (path != null) {
      container.read(routerProvider).go(path);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
  }
}

/// A database in memory. It also works inside of `testWidgets`, where time
/// stands still.
AppDatabase memoryDatabase() {
  // Every test has its own, so the warning about two databases is wrong here.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

/// Waits until [test] is true. For work that runs in the background. Not for
/// widget tests, where time only moves with `tester.pump`.
Future<void> eventually(bool Function() test) async {
  final time = Stopwatch()..start();
  while (!test()) {
    if (time.elapsed > const Duration(seconds: 5)) {
      fail('This did not happen within 5 seconds');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
