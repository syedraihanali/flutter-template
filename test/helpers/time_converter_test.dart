import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/helpers/time_converter.dart';

void main() {
  final DateTime now = DateTime(2026, 3, 1, 15); // first day of a month

  /// Local time as the server sends it.
  String utc(DateTime local) => local.toUtc().toIso8601String();
  String shown(DateTime local) =>
      TimeConverter.formatCustomDate(utc(local), now: now);

  test('a time without a zone is UTC', () {
    final DateTime expected = DateTime.utc(2026, 12, 28, 10, 30).toLocal();
    for (final String text in [
      '2026-12-28T10:30:00Z',
      '2026-12-28 10:30:00',
      '2026-12-28T10:30:00.000',
      '2026-12-28T12:30:00+02:00',
      '2026-12-28T12:30:00+0200',
    ]) {
      expect(TimeConverter.toLocal(text), expected, reason: text);
    }
  });

  test('a date alone stays on its day', () {
    expect(
        TimeConverter.convertUtcToLocal('1999-01-31',
            customFormat: 'yyyy-MM-dd'),
        '1999-01-31');
  });

  test('text for chats and lists', () {
    expect(shown(DateTime(2026, 3, 1, 9, 5)), '09:05');
    expect(shown(DateTime(2026, 2, 28, 23)), 'Yesterday');
    expect(shown(DateTime(2026, 2, 26, 12)), 'Thu');
    expect(shown(DateTime(2026, 2, 3, 12)), '3 Feb');
    expect(shown(DateTime(2025, 12, 31, 12)), '31 Dec 2025');
    expect(
        TimeConverter.formatCustomDate(utc(DateTime(2025, 12, 31, 12)),
            now: DateTime(2026, 1, 1, 1)),
        'Yesterday');
  });

  test('text that is not a date stays as it is', () {
    expect(TimeConverter.formatCustomDate('soon'), 'soon');
    expect(TimeConverter.convertUtcToLocal(''), '');
  });
}
