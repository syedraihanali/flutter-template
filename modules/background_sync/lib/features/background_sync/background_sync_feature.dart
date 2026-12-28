import 'package:workmanager/workmanager.dart';

import '../../app/setup.dart';
import '../../core/bootstrap.dart';
import '../../core/ui.dart';

/// Runs in its own isolate, without any page.
@pragma('vm:entry-point')
void backgroundSync() => Workmanager().executeTask(
  (_, _) => runInBackground(createSetup(), (container) async {
    // A failed sync is no failed task. The next one comes anyway.
    await container.read(syncProvider.notifier).sync();
    return true;
  }),
);

/// Asks the phone to sync the data every now and then.
final class BackgroundSyncFeature extends AppFeature {
  const BackgroundSyncFeature();

  /// The same text is in `ios/Runner/Info.plist`.
  static const String _id = 'app.background-sync';
  static const Duration _every = Duration(hours: 6);

  @override
  String get name => 'background_sync';

  @override
  Future<void> onStart(Ref ref) async {
    if (!ref.read(syncProvider).isEnabled) return;
    await Workmanager().initialize(backgroundSync);
    await Workmanager().registerPeriodicTask(
      _id,
      _id,
      frequency: _every, // Android
      initialDelay: _every, // iOS
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  /// Nothing of the old user may be downloaded any more.
  @override
  Future<void> onLogout(Ref ref) => Workmanager().cancelByUniqueName(_id);

  @override
  Future<void> onLogin(Ref ref) => onStart(ref);
}
