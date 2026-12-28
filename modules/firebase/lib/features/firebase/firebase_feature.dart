import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../core/ui.dart';
import '../../firebase_options.dart';
import 'controller/analytics.dart';
import 'controller/push_messages.dart';
import 'data/crash_reports.dart';
import 'presentation/analytics_setting.dart';

/// Connects the app with Firebase. No other file of the app knows about it, so
/// removing the module is all it takes to leave Firebase.
final class FirebaseFeature extends AppFeature {
  const FirebaseFeature();

  /// False before `flutterfire configure` and when the start failed. The app
  /// works anyway.
  static bool get isReady => Firebase.apps.isNotEmpty;

  @override
  String get name => 'firebase';

  @override
  List<StartupStep> get startupSteps => const [StartupStep('Firebase', _start)];

  static Future<void> _start() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    ErrorReporting.reporter = CrashlyticsReporter(FirebaseCrashlytics.instance);
    FirebaseMessaging.onBackgroundMessage(onBackgroundPush);
  }

  @override
  List<Widget> get settings => const [AnalyticsSetting()];

  @override
  Future<void> onStart(Ref ref) async {
    if (!isReady) return;
    ref
      ..read(analyticsProvider)
      ..read(pushMessagesProvider);
  }

  @override
  Future<void> onLogin(Ref ref) async {
    if (isReady) await ref.read(pushMessagesProvider).registerIfAllowed();
  }

  /// The next user of this phone must not get the messages of the last one.
  @override
  Future<void> onLogout(Ref ref) async {
    if (isReady) await ref.read(pushMessagesProvider).unregister();
  }
}
