import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// An amount of money in the smallest unit: 1299 cents, not 12.99.
///
/// Computers cannot store 0.1 exactly, so sums of doubles are sometimes a cent
/// wrong. Store [minor] and [currency] in the database and send them to the
/// server.
///
/// ```dart
/// const price = Money(1299, 'USD');
/// (price * 3).text('en'); // $38.97
/// ```
@immutable
final class Money implements Comparable<Money> {
  const Money(this.minor, this.currency);

  const Money.zero(this.currency) : minor = 0;

  /// From a number such as 12.99, the way many servers send it.
  factory Money.of(num amount, String currency) =>
      Money((amount * pow(10, _digits(currency))).round(), currency);

  /// Reads what a user typed: `12.99`, `12,99` or `1,299.00`. Null when it is
  /// no amount.
  static Money? tryParse(String text, String currency) {
    var number = text.replaceAll(RegExp('[^0-9.,-]'), '');
    final lastMark = max(number.lastIndexOf('.'), number.lastIndexOf(','));
    if (lastMark >= 0) {
      final decimals = number.length - lastMark - 1;
      final marks = RegExp('[.,]').allMatches(number).length;
      // "1,299" is a thousand, "12,99" and "1,299.00" have cents.
      final hasDecimals = decimals != 3 || (marks > 1 && _isMixed(number));
      final whole = number
          .substring(0, lastMark)
          .replaceAll(RegExp('[.,]'), '');
      final rest = number.substring(lastMark + 1);
      number = hasDecimals ? '$whole.$rest' : '$whole$rest';
    }
    final amount = num.tryParse(number);
    return amount == null ? null : Money.of(amount, currency);
  }

  static bool _isMixed(String number) =>
      number.contains('.') && number.contains(',');

  final int minor;

  /// The ISO code, such as `USD`, `EUR` or `BDT`.
  final String currency;

  /// 12.99, only for showing or for a server that wants it.
  double get amount => minor / pow(10, _digits(currency));

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;

  Money operator +(Money other) => _same(other, minor + other.minor);
  Money operator -(Money other) => _same(other, minor - other.minor);
  Money operator -() => Money(-minor, currency);
  Money operator *(num factor) => Money((minor * factor).round(), currency);
  bool operator <(Money other) => compareTo(other) < 0;
  bool operator >(Money other) => compareTo(other) > 0;

  /// 15 % of 20 € is `total.percent(15)`.
  Money percent(num percent) => this * (percent / 100);

  /// Shares the amount without losing a cent: 10.00 for 3 people is 3.34, 3.33
  /// and 3.33.
  List<Money> split(int parts) {
    final base = minor ~/ parts;
    final rest = minor.remainder(parts);
    return [
      for (var i = 0; i < parts; i++)
        Money(base + (i < rest.abs() ? rest.sign : 0), currency),
    ];
  }

  /// `$12.99`, written the way the [language] does it.
  String text(String language, {bool hideZeroDecimals = false}) {
    final digits = _digits(currency);
    final isWhole = minor % pow(10, digits) == 0;
    return NumberFormat.simpleCurrency(
      locale: language,
      name: currency,
      decimalDigits: hideZeroDecimals && isWhole ? 0 : digits,
    ).format(amount);
  }

  @override
  int compareTo(Money other) => _same(other, minor).minor - other.minor;

  Money _same(Money other, int minor) {
    if (other.currency != currency) {
      throw ArgumentError('$currency and ${other.currency} cannot be mixed');
    }
    return Money(minor, currency);
  }

  /// Most currencies have 2 decimals, yen has none, Kuwaiti dinar has 3.
  static int _digits(String currency) => switch (currency) {
    'BIF' ||
    'CLP' ||
    'DJF' ||
    'GNF' ||
    'ISK' ||
    'JPY' ||
    'KMF' ||
    'KRW' ||
    'PYG' ||
    'RWF' ||
    'UGX' ||
    'VND' ||
    'VUV' ||
    'XAF' ||
    'XOF' ||
    'XPF' => 0,
    'BHD' || 'IQD' || 'JOD' || 'KWD' || 'LYD' || 'OMR' || 'TND' => 3,
    _ => 2,
  };

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => '$amount $currency';
}
