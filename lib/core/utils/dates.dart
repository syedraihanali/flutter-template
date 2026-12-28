import 'package:clock/clock.dart';
import 'package:intl/intl.dart';

import '../../gen/l10n/app_localizations.dart';

/// Calendar math. All of it works on the date as the user sees it, so call
/// `toLocal()` on a time from the server or the database first.
///
/// The app asks `clock.now()` for the time instead of `DateTime.now()`. A test
/// can then choose the date: `withClock(Clock.fixed(date), () { ... })`.
extension DateTools on DateTime {
  DateTime get dayStart => DateTime(year, month, day);

  /// The first moment of the next day. Use `<`, not `<=`, to compare with it.
  DateTime get dayEnd => DateTime(year, month, day + 1);

  /// Monday. For a week that starts on Sunday pass [DateTime.sunday].
  DateTime weekStart({int firstDay = DateTime.monday}) =>
      DateTime(year, month, day - (weekday - firstDay) % 7);

  DateTime get monthStart => DateTime(year, month);

  /// The same time of day on another day. (`add(Duration(days: 1))` is an hour
  /// off when the clock changes.)
  DateTime plusDays(int days) =>
      DateTime(year, month, day + days, hour, minute, second);

  /// The same day in another month, or its last day: 31 January + 1 = 28
  /// February.
  DateTime plusMonths(int months) {
    final lastDay = DateTime(year, month + months + 1, 0).day;
    return DateTime(
      year,
      month + months,
      day < lastDay ? day : lastDay,
      hour,
      minute,
      second,
    );
  }

  /// This day at another time.
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(year, month, day, hour, minute);

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// How many midnights lie between: tomorrow is 1, yesterday is -1.
  int daysFrom(DateTime other) => DateTime.utc(
    year,
    month,
    day,
  ).difference(DateTime.utc(other.year, other.month, other.day)).inDays;

  bool get isToday => isSameDay(clock.now());

  /// The age of somebody who was born on this date.
  int get age {
    final today = clock.now();
    final hadBirthday =
        today.month > month || (today.month == month && today.day >= day);
    return today.year - year - (hadBirthday ? 0 : 1);
  }

  /// `2026-05-01`, for a server that wants a plain date.
  String get isoDay => toIso8601String().substring(0, 10);
}

/// Dates as text, in the language of the user. Every method turns UTC into
/// local time by itself.
extension DateText on DateTime {
  /// `14:05` or `2:05 PM`
  String timeText(AppLocalizations l10n) =>
      DateFormat.jm(l10n.localeName).format(toLocal());

  /// `1 May 2026`, without the year when it is this year.
  String dayText(AppLocalizations l10n) {
    final date = toLocal();
    final isThisYear = date.year == clock.now().year;
    return (isThisYear
            ? DateFormat.MMMd(l10n.localeName)
            : DateFormat.yMMMd(l10n.localeName))
        .format(date);
  }

  /// `Today`, `Tomorrow`, `Friday` or `May 1`
  String friendlyDay(AppLocalizations l10n) {
    final date = toLocal();
    final days = date.daysFrom(clock.now());
    return switch (days) {
      0 => l10n.today,
      1 => l10n.tomorrow,
      -1 => l10n.yesterday,
      > 1 && < 7 => DateFormat.EEEE(l10n.localeName).format(date),
      _ => dayText(l10n),
    };
  }

  /// `Today, 14:05`
  String friendlyText(AppLocalizations l10n) =>
      '${friendlyDay(l10n)}, ${timeText(l10n)}';

  /// How long ago it was: `now`, `5 min`, `3 h`, `2 d`, then the date. For
  /// chats and feeds.
  String agoText(AppLocalizations l10n) {
    final passed = clock.now().difference(this);
    if (passed.inMinutes < 1) return l10n.agoNow;
    if (passed.inHours < 1) return l10n.agoMinutes(passed.inMinutes);
    if (passed.inDays < 1) return l10n.agoHours(passed.inHours);
    if (passed.inDays < 7) return l10n.agoDays(passed.inDays);
    return dayText(l10n);
  }
}

extension DurationText on Duration {
  /// `4:05` or `1:04:05`, for calls, songs and timers.
  String get clockText {
    String two(int number) => number.toString().padLeft(2, '0');
    final minutes = inMinutes.remainder(60);
    final seconds = two(inSeconds.remainder(60));
    return inHours == 0
        ? '$minutes:$seconds'
        : '$inHours:${two(minutes)}:$seconds';
  }

  /// `45 min` or `1 h 20 min`
  String text(AppLocalizations l10n) {
    final minutes = inMinutes.remainder(60);
    return [
      if (inHours > 0) l10n.hours(inHours),
      if (minutes > 0 || inHours == 0) l10n.minutes(minutes),
    ].join(' ');
  }
}
