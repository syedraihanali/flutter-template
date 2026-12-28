import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../gen/l10n/app_localizations.dart';
import 'app.dart';
import 'app_setup.dart';
import 'auth/session.dart';
import 'config/app_version.dart';
import 'errors/error_reporting.dart';
import 'errors/failure.dart';
import 'feature/app_feature.dart';
import 'logging/log.dart';
import 'network/response_cache.dart';
import 'notifications/notifications.dart';
import 'storage/key_value_store.dart';
import 'sync/sync_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/page_states.dart';

/// Starts the app. `main()` only calls this.
///
/// 1. Errors are caught from the first line on.
/// 2. Settings, version, login and the [AppFeature.startupSteps] are loaded while
///    the splash screen is visible. Nothing here waits for the server.
/// 3. The first page opens.
/// 4. After that the features start, and the sync begins.
///
/// When step 2 fails, the user sees an error with "Try again" instead of a white
/// screen.
Future<void> bootstrap(AppSetup setup) async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorReporting.install();
  final time = Stopwatch()..start();
  try {
    final container = await _prepare(setup);
    runApp(UncontrolledProviderScope(container: container, child: const App()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Log.i('First page after ${time.elapsedMilliseconds} ms', tag: 'start');
      unawaited(container.read(afterStartProvider));
    });
  } catch (error, stackTrace) {
    ErrorReporting.report(
      error,
      stackTrace,
      reason: 'The app did not start',
      isFatal: true,
    );
    runApp(_StartFailed(setup, error));
  }
}

Future<ProviderContainer> _prepare(AppSetup setup) async {
  Log.i('Environment: ${setup.config.environment.name}', tag: 'start');
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  unawaited(SystemChrome.setPreferredOrientations(setup.orientations));
  return _open(setup);
}

Future<ProviderContainer> _open(AppSetup setup) async {
  final (store, version) = await (
    DeviceKeyValueStore.open(),
    _readVersion(),
  ).wait;
  for (final feature in setup.features) {
    for (final step in feature.startupSteps) {
      await runStartupStep(step);
    }
  }
  final container = createContainer(setup, store: store, version: version);
  await container.read(sessionProvider.notifier).restore();
  return container;
}

/// Runs [job] without any page, for work that the phone starts by itself while
/// the app is closed: a push message or a regular sync.
///
/// It has its own providers and shares only the database, the settings and the
/// login with the app. Everything is closed again when [job] is done.
///
/// ```dart
/// @pragma('vm:entry-point')
/// Future<void> onPushMessage(RemoteMessage message) => runInBackground(
///   createSetup(),
///   (container) => container.read(syncProvider.notifier).sync(),
/// );
/// ```
Future<T> runInBackground<T>(
  AppSetup setup,
  Future<T> Function(ProviderContainer container) job,
) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized(); // this isolate knows no plugins yet
  ErrorReporting.install();
  final container = await _open(setup);
  try {
    return await job(container);
  } finally {
    container.dispose();
  }
}

/// All providers of the app. Tests use it with stores in memory.
@visibleForTesting
ProviderContainer createContainer(
  AppSetup setup, {
  required KeyValueStore store,
  AppVersion version = const AppVersion(),
  List<Override> overrides = const [],
}) => ProviderContainer(
  overrides: [
    appSetupProvider.overrideWithValue(setup),
    keyValueStoreProvider.overrideWithValue(store),
    appVersionProvider.overrideWithValue(version),
    for (final feature in setup.features) ...feature.overrides,
    ...overrides,
  ],
  observers: const [_ErrorObserver()],
  // Requests are repeated by the network layer, and pages have "Try again". A
  // provider that also repeats by itself would only hide an error.
  retry: (_, _) => null,
);

@visibleForTesting
Future<void> runStartupStep(StartupStep step) async {
  final time = Stopwatch()..start();
  try {
    await step.run().timeout(step.timeout);
    Log.i('${step.name}: ${time.elapsedMilliseconds} ms', tag: 'start');
  } catch (error, stackTrace) {
    if (step.isRequired) rethrow;
    ErrorReporting.report(error, stackTrace, reason: '${step.name} failed');
  }
}

Future<AppVersion> _readVersion() async {
  final info = await PackageInfo.fromPlatform();
  return AppVersion(
    name: info.version,
    build: int.tryParse(info.buildNumber) ?? 0,
    packageId: info.packageName,
  );
}

/// Work that can wait until the user sees the first page.
@visibleForTesting
final afterStartProvider = Provider<Future<void>>((ref) async {
  for (final feature in ref.read(featuresProvider)) {
    try {
      await feature.onStart(ref);
    } catch (error, stackTrace) {
      ErrorReporting.report(error, stackTrace, reason: feature.name);
    }
  }
  ref.read(syncProvider);
  if (ref.read(notificationsProvider) case final DeviceNotifications device) {
    await device.openStartLink();
  }
  await ref.read(responseCacheProvider).forgetOld();
});

/// Reports every provider that fails, also when no page shows the error.
final class _ErrorObserver extends ProviderObserver {
  const _ErrorObserver();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) => ErrorReporting.report(
    error,
    stackTrace,
    reason: '${context.provider} failed',
  );
}

class _StartFailed extends StatelessWidget {
  const _StartFailed(this.setup, this.error);

  final AppSetup setup;
  final Object error;

  @override
  Widget build(BuildContext context) => ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(setup.themes.first, Brightness.light),
      darkTheme: AppTheme.build(setup.themes.first, Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SafeArea(
          child: ErrorView(
            error: Failure.from(error),
            onRetry: () => bootstrap(setup),
          ),
        ),
      ),
    ),
  );
}
