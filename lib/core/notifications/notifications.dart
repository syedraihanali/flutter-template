import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import '../../gen/l10n/app_localizations.dart';
import '../l10n/language.dart';
import '../logging/log.dart';
import '../routing/app_router.dart';
import '../theme/theme_controller.dart';
import '../utils/id.dart';
import 'app_notification.dart';

export 'app_notification.dart';

/// Notifications that the phone shows by itself, also without internet and
/// while the app is closed.
///
/// ```dart
/// final notifications = ref.read(notificationsProvider);
/// if (await notifications.askPermission()) {
///   await notifications.schedule(
///     AppNotification(id: 'water', title: 'Drink some water', link: Routes.home),
///     DateTime.now().at(9),
///     repeat: NotificationRepeat.daily,
///   );
/// }
/// ```
///
/// Messages from a server need the Firebase module, see docs/notifications.md.
abstract interface class Notifications {
  /// Shows the question of the system. Call it when the user switches on
  /// something that needs it, never at startup. The system asks only once, after
  /// a "no" the user has to use [openSettings].
  Future<bool> askPermission();

  Future<bool> isAllowed();

  /// Opens the settings of the phone for this app.
  Future<void> openSettings();

  /// Shows it now.
  Future<void> show(AppNotification notification);

  /// Shows it at [time]. A repeated one starts at the next fitting time, so
  /// [time] may be in the past.
  ///
  /// Android may delay it by some minutes to save battery. For an alarm clock
  /// pass [isExact], and read docs/notifications.md first, because that needs a
  /// permission.
  Future<void> schedule(
    AppNotification notification,
    DateTime time, {
    NotificationRepeat repeat = NotificationRepeat.never,
    bool isExact = false,
  });

  /// Removes a notification that is visible or scheduled.
  Future<void> cancel(String id);

  Future<void> cancelAll();
}

final notificationsProvider = Provider<Notifications>(DeviceNotifications.new);

final class DeviceNotifications implements Notifications {
  DeviceNotifications(this._ref);

  final Ref _ref;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// The plugin is started when it is needed for the first time.
  late final Future<void> _started = _start();
  late final Future<void> _zoneIsKnown = _findZone();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation();

  Future<void> _start() => _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: (response) =>
        openLink(_ref, response.payload),
  );

  static Future<void> _findZone() async {
    zones.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (error) {
      Log.w('Unknown time zone', tag: 'notifications', error: error);
    }
  }

  /// Opens the page of the notification that started the app. Called once by
  /// `bootstrap`.
  Future<void> openStartLink() async {
    await _started;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      openLink(_ref, details?.notificationResponse?.payload);
    }
  }

  @override
  Future<bool> askPermission() async {
    await _started;
    return await _android?.requestNotificationsPermission() ??
        await _ios?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  @override
  Future<bool> isAllowed() async {
    await _started;
    return await _android?.areNotificationsEnabled() ??
        (await _ios?.checkPermissions())?.isEnabled ??
        false;
  }

  @override
  Future<void> openSettings() async {
    await _started;
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> show(AppNotification notification) async {
    await _started;
    await _plugin.show(
      id: Id.number(notification.id),
      title: notification.title,
      body: notification.text,
      payload: notification.link,
      notificationDetails: _details(notification),
    );
  }

  @override
  Future<void> schedule(
    AppNotification notification,
    DateTime time, {
    NotificationRepeat repeat = NotificationRepeat.never,
    bool isExact = false,
  }) async {
    final at = nextTime(time, repeat, clock.now());
    if (at == null) return cancel(notification.id); // too late
    await (_started, _zoneIsKnown).wait;
    final mayBeExact =
        isExact && (await _android?.canScheduleExactNotifications() ?? true);
    await _plugin.zonedSchedule(
      id: Id.number(notification.id),
      title: notification.title,
      body: notification.text,
      payload: notification.link,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: _details(notification),
      androidScheduleMode: mayBeExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: switch (repeat) {
        NotificationRepeat.never => null,
        NotificationRepeat.daily => DateTimeComponents.time,
        NotificationRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
        NotificationRepeat.monthly => DateTimeComponents.dayOfMonthAndTime,
        NotificationRepeat.yearly => DateTimeComponents.dateAndTime,
      },
    );
  }

  @override
  Future<void> cancel(String id) async {
    await _started;
    await _plugin.cancel(id: Id.number(id));
  }

  @override
  Future<void> cancelAll() async {
    await _started;
    await _plugin.cancelAll();
  }

  NotificationDetails _details(AppNotification notification) {
    final channel = notification.channel ?? NotificationChannel.general;
    final locale = _ref.read(localeProvider);
    final l10n = lookupAppLocalizations(
      locale ?? _ref.read(systemLocaleProvider),
    );
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name(l10n),
        importance: channel.isImportant
            ? Importance.high
            : Importance.defaultImportance,
        priority: channel.isImportant
            ? Priority.high
            : Priority.defaultPriority,
        playSound: channel.hasSound,
        color: _ref.read(themeProvider).brand.primary,
        groupKey: notification.group,
        // The whole text, not only the first line.
        styleInformation: notification.text == null
            ? null
            : BigTextStyleInformation(notification.text!),
      ),
      iOS: DarwinNotificationDetails(
        presentSound: channel.hasSound,
        threadIdentifier: notification.group ?? channel.id,
      ),
    );
  }
}

/// The first time at or after [now] that fits. Null when [time] is over and
/// nothing is repeated.
@visibleForTesting
DateTime? nextTime(DateTime time, NotificationRepeat repeat, DateTime now) {
  final local = time.toLocal();
  if (!local.isBefore(now)) return local;
  DateTime moved(int count) => switch (repeat) {
    NotificationRepeat.never => local,
    NotificationRepeat.daily => _on(local, day: local.day + count),
    NotificationRepeat.weekly => _on(local, day: local.day + 7 * count),
    NotificationRepeat.monthly => _on(local, month: local.month + count),
    NotificationRepeat.yearly => _on(local, year: local.year + count),
  };
  if (repeat == NotificationRepeat.never) return null;
  final passed = now.difference(local).inDays;
  // Jumps close to today, then goes on step by step.
  var count = switch (repeat) {
    NotificationRepeat.daily => passed,
    NotificationRepeat.weekly => passed ~/ 7,
    NotificationRepeat.monthly => passed ~/ 31,
    _ => passed ~/ 366,
  };
  while (true) {
    final next = moved(count++);
    // The 31st does not exist in every month. Then that month is left out, the
    // way the phone does it.
    final exists =
        repeat == NotificationRepeat.daily ||
        repeat == NotificationRepeat.weekly ||
        next.day == local.day;
    if (exists && !next.isBefore(now)) return next;
  }
}

DateTime _on(DateTime time, {int? year, int? month, int? day}) => DateTime(
  year ?? time.year,
  month ?? time.month,
  day ?? time.day,
  time.hour,
  time.minute,
);

/// Remembers notifications instead of showing them, for tests.
final class MemoryNotifications implements Notifications {
  bool isPermitted = true;

  final List<AppNotification> shown = [];

  /// By the id of the notification.
  final Map<
    String,
    ({AppNotification notification, DateTime time, NotificationRepeat repeat})
  >
  scheduled = {};

  @override
  Future<bool> askPermission() async => isPermitted;

  @override
  Future<bool> isAllowed() async => isPermitted;

  @override
  Future<void> openSettings() async {}

  @override
  Future<void> show(AppNotification notification) async =>
      shown.add(notification);

  @override
  Future<void> schedule(
    AppNotification notification,
    DateTime time, {
    NotificationRepeat repeat = NotificationRepeat.never,
    bool isExact = false,
  }) async => scheduled[notification.id] = (
    notification: notification,
    time: time,
    repeat: repeat,
  );

  @override
  Future<void> cancel(String id) async => scheduled.remove(id);

  @override
  Future<void> cancelAll() async => scheduled.clear();
}
