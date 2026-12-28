import 'package:flutter/foundation.dart';

import '../../gen/l10n/app_localizations.dart';

/// A kind of notification. The user can switch every kind off in the settings of
/// Android, so make one for each topic: reminders, chat, offers.
@immutable
final class NotificationChannel {
  const NotificationChannel({
    required this.id,
    required this.name,
    this.isImportant = true,
    this.hasSound = true,
  });

  static final NotificationChannel general = NotificationChannel(
    id: 'general',
    name: (l10n) => l10n.channelGeneral,
  );

  /// Never change it later. Android keeps the settings of the user under this
  /// id.
  final String id;

  /// Shown in the settings of the phone.
  final String Function(AppLocalizations l10n) name;

  /// Slides into the screen. Otherwise it only appears in the list.
  final bool isImportant;
  final bool hasSound;
}

/// What a notification says and what a tap on it opens.
@immutable
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    this.text,
    this.link,
    this.channel,
    this.group,
  });

  /// A new notification with the same id replaces the old one: `task-$taskId`.
  final String id;
  final String title;
  final String? text;

  /// The page that a tap opens, from `Routes`.
  final String? link;

  /// [NotificationChannel.general] when null.
  final NotificationChannel? channel;

  /// Notifications of the same group are shown together, such as the messages
  /// of one chat.
  final String? group;
}

/// How often a scheduled notification comes back.
enum NotificationRepeat { never, daily, weekly, monthly, yearly }
