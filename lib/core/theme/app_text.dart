import 'package:flutter/widgets.dart';

import '../ui/scale.dart';

/// Text styles.
///
/// By purpose: `AppText.title`, `AppText.body`, `AppText.caption`.
/// By the numbers in Figma: `AppText.s14.w600` is 14 px and semi bold.
///
/// They have no color. The text then uses the color of its place, which is right
/// in light and dark mode. For another color:
/// `AppText.body.colored(context.colors.textMuted)`.
abstract final class AppText {
  // By purpose. Change these to change the whole app.

  static TextStyle get display => s32.bold.lineHeight(1.2);
  static TextStyle get headline => s24.bold.lineHeight(1.25);
  static TextStyle get title => s18.w600.lineHeight(1.3);
  static TextStyle get subtitle => s16.w600.lineHeight(1.35);
  static TextStyle get body => s14.w400.lineHeight(1.45);
  static TextStyle get label => s14.w600.lineHeight(1.35);
  static TextStyle get caption => s12.w400.lineHeight(1.4);

  // By size

  static TextStyle get s10 => size(10);
  static TextStyle get s12 => size(12);
  static TextStyle get s14 => size(14);
  static TextStyle get s16 => size(16);
  static TextStyle get s18 => size(18);
  static TextStyle get s20 => size(20);
  static TextStyle get s24 => size(24);
  static TextStyle get s28 => size(28);
  static TextStyle get s32 => size(32);
  static TextStyle get s40 => size(40);

  /// Any other size, as written in Figma.
  static TextStyle size(double size) => TextStyle(fontSize: size.sp);
}

extension TextStyleTools on TextStyle {
  TextStyle get w300 => copyWith(fontWeight: FontWeight.w300);
  TextStyle get w400 => copyWith(fontWeight: FontWeight.w400);
  TextStyle get w500 => copyWith(fontWeight: FontWeight.w500);
  TextStyle get w600 => copyWith(fontWeight: FontWeight.w600);
  TextStyle get bold => copyWith(fontWeight: FontWeight.w700);
  TextStyle get w800 => copyWith(fontWeight: FontWeight.w800);

  TextStyle get italic => copyWith(fontStyle: FontStyle.italic);
  TextStyle get underlined => copyWith(decoration: TextDecoration.underline);
  TextStyle get crossedOut => copyWith(decoration: TextDecoration.lineThrough);

  /// All digits have the same width, so a clock or a price does not jump.
  TextStyle get steadyDigits =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  TextStyle colored(Color color) => copyWith(color: color);

  /// The line height in Figma divided by the font size: 20 / 14 = 1.43.
  TextStyle lineHeight(double factor) => copyWith(height: factor);
}
