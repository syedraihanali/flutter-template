import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/notifications/notifications.dart';

void main() {
  final now = DateTime(2026, 3, 15, 12);

  DateTime? next(DateTime time, NotificationRepeat repeat) =>
      nextTime(time, repeat, now);

  test('a time in the future stays as it is', () {
    final time = DateTime(2026, 3, 16, 9);
    for (final repeat in NotificationRepeat.values) {
      expect(next(time, repeat), time);
    }
  });

  test('a time that is over only counts when it repeats', () {
    final time = DateTime(2026, 1, 5, 9); // a Monday
    expect(next(time, NotificationRepeat.never), isNull);
    expect(next(time, NotificationRepeat.daily), DateTime(2026, 3, 16, 9));
    expect(next(time, NotificationRepeat.weekly), DateTime(2026, 3, 16, 9));
    expect(next(time, NotificationRepeat.monthly), DateTime(2026, 4, 5, 9));
    expect(next(time, NotificationRepeat.yearly), DateTime(2027, 1, 5, 9));
  });

  test('later today is still today', () {
    expect(
      next(DateTime(2026, 3, 1, 18), NotificationRepeat.daily),
      DateTime(2026, 3, 15, 18),
    );
  });

  test('the 31st skips short months', () {
    expect(
      next(DateTime(2025, 10, 31, 9), NotificationRepeat.monthly),
      DateTime(2026, 3, 31, 9),
    );
    expect(
      nextTime(
        DateTime(2026, 1, 31, 9),
        NotificationRepeat.monthly,
        DateTime(2026, 2, 10),
      ),
      DateTime(2026, 3, 31, 9),
    );
  });

  test('29 February comes back in a leap year', () {
    expect(
      next(DateTime(2024, 2, 29, 9), NotificationRepeat.yearly),
      DateTime(2028, 2, 29, 9),
    );
  });
}
