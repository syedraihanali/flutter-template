import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../app/setup.dart';
import '../../../core/bootstrap.dart';
import '../../../core/core.dart';
import '../../../firebase_options.dart';

/// A message that arrives while the app is closed. The phone shows it by
/// itself. One with `data: {"sync": "true"}` also brings the new data, so it is
/// there before the user opens the app.
@pragma('vm:entry-point')
Future<void> onBackgroundPush(RemoteMessage message) async {
  if (message.data['sync'] != 'true') return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await runInBackground(
    createSetup(),
    (container) => container.read(syncProvider.notifier).sync(),
  );
}

/// Messages from the server while the app is closed or open.
///
/// The server puts the page into `data.link`, such as `/task/42`. The user is
/// asked for permission where it makes sense, with
/// `notificationsProvider.askPermission()`. This class only registers the phone
/// once there is a permission.
final pushMessagesProvider = Provider<PushMessages>((ref) {
  final push = PushMessages(ref, FirebaseMessaging.instance).._start();
  ref.onDispose(push._stop);
  return push;
});

final class PushMessages {
  PushMessages(this._ref, this._messaging);

  final Ref _ref;
  final FirebaseMessaging _messaging;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  void _start() {
    _subscriptions.addAll([
      _messaging.onRegistered.listen(_sendToServer),
      FirebaseMessaging.onMessage.listen(_receive),
      FirebaseMessaging.onMessageOpenedApp.listen(_open),
    ]);
    // The permission may have been given in the settings of the phone.
    _ref.listen(appLifecycleProvider, (_, _) => unawaited(registerIfAllowed()));
    unawaited(_startOnPhone());
  }

  void _stop() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
  }

  Future<void> _startOnPhone() async {
    // iOS shows messages itself while the app is open.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    await registerIfAllowed();
    final first = await _messaging.getInitialMessage();
    if (first != null) _open(first);
  }

  /// Never shows a question.
  Future<void> registerIfAllowed() async {
    if (!_ref.read(sessionProvider).isLoggedIn) return;
    final settings = await _messaging.getNotificationSettings();
    final isAllowed =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
    if (isAllowed) await _messaging.register(); // the id comes in onRegistered
  }

  Future<void> unregister() => _messaging.unregister();

  /// Firebase calls this often with the same id. The server simply stores the
  /// newest time.
  Future<void> _sendToServer(String installationId) async {
    if (!_ref.read(sessionProvider).isLoggedIn) return;
    await _ref
        .read(apiClientProvider)
        .post(
          '/devices',
          data: {
            'fid': installationId,
            'platform': defaultTargetPlatform.name,
            'language': _ref.read(languageTagProvider),
          },
        );
  }

  Future<void> _receive(RemoteMessage message) async {
    if (message.data['sync'] == 'true') {
      unawaited(_ref.read(syncProvider.notifier).sync());
    }
    final notification = message.notification;
    // Android shows nothing while the app is open, so the app does it.
    if (notification == null ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await _ref
        .read(notificationsProvider)
        .show(
          AppNotification(
            id: message.messageId ?? Id.create(),
            title: notification.title ?? '',
            text: notification.body,
            link: _linkIn(message),
          ),
        );
  }

  void _open(RemoteMessage message) => openLink(_ref, _linkIn(message));

  static String? _linkIn(RemoteMessage message) =>
      message.data['link'] as String?;
}
