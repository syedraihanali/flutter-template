import 'package:intl/intl.dart';

/// Server times (UTC) as text in the time of the phone.
///
/// A time without a zone, such as `2026-12-28 10:30:00`, is read as UTC. A date
/// without a time, such as a birthday, is never moved to another day. Text that
/// is not a date is returned as it is.
final class TimeConverter {
  TimeConverter._();

  static final RegExp _zone = RegExp(r'(Z|[+-]\d{2}(:?\d{2})?)$');

  static DateTime? toLocal(String time) {
    final String text = time.trim().toUpperCase();
    final DateTime? date = DateTime.tryParse(text);
    if (date == null || !text.contains(':')) return date;
    return _zone.hasMatch(text)
        ? date.toLocal()
        : DateTime.parse('${text}Z').toLocal();
  }

  static String convertUtcToLocal(String utcTime, {String? customFormat}) {
    final DateTime? date = toLocal(utcTime);
    if (date == null) return utcTime;
    return DateFormat(customFormat ?? 'yyyy-MM-dd HH:mm:ss').format(date);
  }

  /// For chats and lists: `14:30`, `Yesterday`, `Mon`, `3 Dec`, `3 Dec 2025`.
  static String formatCustomDate(String utcTime, {DateTime? now}) {
    final DateTime? date = toLocal(utcTime);
    if (date == null) return utcTime;

    final DateTime today = now ?? DateTime.now();
    // Counted in calendar days, so months, years and clock changes are right.
    final int daysAgo = DateTime.utc(today.year, today.month, today.day)
        .difference(DateTime.utc(date.year, date.month, date.day))
        .inDays;

    if (daysAgo == 0) return DateFormat('HH:mm').format(date);
    if (daysAgo == 1) return 'Yesterday';
    if (daysAgo > 1 && daysAgo < 7) return DateFormat('EE').format(date);
    return DateFormat(date.year == today.year ? 'd MMM' : 'd MMM yyyy')
        .format(date);
  }
}
