import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'session.dart';

/// Push notifications with Firebase Cloud Messaging. Setup and store rules:
/// recipes/README.md.
///
/// 1. main(): `await Firebase.initializeApp(...)`, then [initialize].
/// 2. performPostLoginActions(): `NotificationService.registerIfAllowed();`
/// 3. A screen where notifications make sense: [askPermission].
/// 4. initState of the home screen: [openLaunchNotification].
/// 5. Session.logout(): `NotificationService.unregister();`
final class NotificationService {
  NotificationService._();

  /// The same id is in AndroidManifest.xml.
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance',
    'Notifications', // shown in the settings of the phone
    importance: Importance.high,
  );

  static FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  static bool get _isAndroid =>
      defaultTargetPlatform == TargetPlatform.android;

  static late void Function(Map<String, dynamic> data) _onTap;

  /// Listens only. It never asks the user anything.
  ///
  /// [onRegistered] sends the id of this installation (FID) to the backend. It
  /// comes back often with the same id: always send it. The backend puts it in
  /// the `fid` field of the message, which replaces the old `token` field.
  ///
  /// [onTap] opens the screen for the `data` of a tapped notification. Check
  /// the values: they come from outside.
  static Future<void> initialize({
    required Future<Object?> Function(String fid) onRegistered,
    required void Function(Map<String, dynamic> data) onTap,
  }) async {
    _onTap = onTap;

    _messaging.onRegistered.listen(
      (fid) {
        if (Session.isLoggedIn) onRegistered(fid);
      },
      onError: (Object error) => log("onRegistered: $error"),
    );
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data));

    if (!_isAndroid) {
      // iOS shows notifications itself while the app is open.
      await _messaging.setForegroundNotificationPresentationOptions(
          alert: true, badge: true, sound: true);
      return;
    }

    // Android does not, so the app shows them.
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (r) => _openPayload(r.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
    FirebaseMessaging.onMessage.listen(_show);
  }

  /// Shows the system question. Call it when the user turns on something that
  /// needs notifications, never at startup, and never make the app depend on
  /// the answer. After a "no" the system does not ask again.
  static Future<bool> askPermission() async {
    final NotificationSettings settings = await _messaging.requestPermission();
    if (!_isAllowed(settings)) return false;
    await _register();
    return true;
  }

  /// Registers this phone for the logged-in user if permission was given
  /// before. Asks nothing.
  static Future<void> registerIfAllowed() async {
    if (_isAllowed(await _messaging.getNotificationSettings())) {
      await _register();
    }
  }

  static bool _isAllowed(NotificationSettings settings) =>
      settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional;

  /// The id arrives in `onRegistered`.
  static Future<void> _register() async {
    try {
      await _messaging.register();
    } catch (error) {
      log("NotificationService.register: $error"); // tried again next start
    }
  }

  /// The next user of this phone must not get the messages of the last one.
  static Future<void> unregister() async {
    try {
      if (_isAndroid) await _local.cancelAll();
      await _messaging.unregister();
    } catch (error) {
      log("NotificationService.unregister: $error");
    }
  }

  static bool _isLaunchHandled = false;

  /// Opens the notification that started the app.
  static Future<void> openLaunchNotification() async {
    if (_isLaunchHandled) return;
    _isLaunchHandled = true;

    final RemoteMessage? message = await _messaging.getInitialMessage();
    if (message != null) return _open(message.data);
    if (!_isAndroid) return;

    final NotificationAppLaunchDetails? launch =
        await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _openPayload(launch!.notificationResponse?.payload);
    }
  }

  static Future<void> _show(RemoteMessage message) async {
    final RemoteNotification? notification = message.notification;
    if (notification == null) return; // data only: nothing to show
    await _local.show(
      // Its own id, so a new notification does not replace the last one.
      id: (message.messageId ?? '${DateTime.now()}').hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      payload: json.encode(message.data),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  static void _openPayload(String? payload) {
    if (payload != null) _open(json.decode(payload));
  }

  static void _open(Map<String, dynamic> data) {
    if (Session.isLoggedIn && data.isNotEmpty) _onTap(data);
  }
}
