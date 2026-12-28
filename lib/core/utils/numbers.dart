import 'dart:math';

import 'package:intl/intl.dart';

/// Numbers as text. [language] is `context.l10n.localeName`, so a German user
/// reads 1.234,5 and an English one 1,234.5.
extension NumberText on num {
  /// `1,234.5`
  String text(String language, {int maxDecimals = 2}) =>
      (NumberFormat.decimalPattern(language)
            ..minimumFractionDigits = 0
            ..maximumFractionDigits = maxDecimals)
          .format(this);

  /// `1.2K`, `3.4M`, for followers and views.
  String compact(String language) =>
      NumberFormat.compact(locale: language).format(this);

  /// `0.25` → `25%`
  String percent(String language, {int decimals = 0}) =>
      NumberFormat.decimalPercentPattern(
        locale: language,
        decimalDigits: decimals,
      ).format(this);

  /// Bytes as `1.5 MB`
  String fileSize(String language) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var size = toDouble();
    var unit = 0;
    while (size >= 1024 && unit < units.length - 1) {
      size /= 1024;
      unit++;
    }
    return '${size.text(language, maxDecimals: size < 10 ? 1 : 0)} '
        '${units[unit]}';
  }

  /// Meters as `850 m` or `1.2 km`
  String distance(String language) => this < 1000
      ? '${round()} m'
      : '${(this / 1000).text(language, maxDecimals: this < 10000 ? 1 : 0)} km';
}

extension NumberTools on num {
  /// Rounds to [places] decimals: `1.2345.roundTo(2)` → `1.23`
  double roundTo(int places) {
    final factor = pow(10, places);
    return (this * factor).round() / factor;
  }

  /// Where this number lies between two others, from 0 to 1. For progress.
  double progress(num from, num to) =>
      from == to ? 1 : ((this - from) / (to - from)).clamp(0, 1).toDouble();
}
