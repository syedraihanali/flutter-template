import 'dart:math';
import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;

extension ColorTools on Color {
  /// Black or white, whichever is easier to read on this color.
  Color get readableText {
    const dark = Color(0xFF111111);
    const light = Color(0xFFFFFFFF);
    // White looks better on a brand color, so it wins when it is good enough.
    if (contrastWith(light) >= 4) return light;
    return contrastWith(dark) >= contrastWith(light) ? dark : light;
  }

  /// How different two colors are, from 1 (equal) to 21 (black on white).
  /// Normal text needs 4.5, big text and icons need 3 (WCAG 2.2, level AA).
  double contrastWith(Color other) {
    final a = computeLuminance();
    final b = other.computeLuminance();
    return (max(a, b) + 0.05) / (min(a, b) + 0.05);
  }

  /// This color, made lighter or darker until text in it can be read on
  /// [background].
  Color readableOn(Color background, {double contrast = 4.5}) {
    final isDark = background.computeLuminance() < 0.18;
    var color = HSLColor.fromColor(this);
    while (color.toColor().contrastWith(background) < contrast) {
      final lightness = color.lightness + (isDark ? 0.02 : -0.02);
      if (lightness <= 0 || lightness >= 1) break;
      color = color.withLightness(lightness);
    }
    return color.toColor();
  }

  Color lighter([double amount = 0.1]) => _changed(amount);
  Color darker([double amount = 0.1]) => _changed(-amount);

  Color _changed(double amount) {
    final color = HSLColor.fromColor(this);
    return color
        .withLightness((color.lightness + amount).clamp(0, 1))
        .toColor();
  }

  /// `#2563EB`, or `#802563EB` when it is transparent.
  String get hex {
    final value = toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#${value.startsWith('FF') ? value.substring(2) : value}';
  }
}

/// Reads `#2563EB`, `2563EB`, `#FF2563EB` or `#26E`. Null when it is no color.
Color? colorFromHex(String text) {
  var hex = text.trim().replaceFirst('#', '');
  if (hex.length == 3) hex = hex.split('').map((c) => c + c).join();
  if (hex.length == 6) hex = 'FF$hex';
  final value = hex.length == 8 ? int.tryParse(hex, radix: 16) : null;
  return value == null ? null : Color(value);
}
