import 'package:material_ui/material_ui.dart';

import 'color_tools.dart';

/// The colors of the app by their purpose. Screens use them through
/// `context.colors`, so they are right in light and in dark mode:
///
/// ```dart
/// Container(color: context.colors.surface)
/// ```
///
/// [AppPalette.light] and [AppPalette.dark] make a complete palette from one
/// brand color. Every other color can be given as well, or changed later with
/// [copyWith].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  factory AppPalette.light({
    required Color primary,
    Color? secondary,
    Color background = const Color(0xFFFBFBFB),
    Color surface = const Color(0xFFFFFFFF),
    Color surfaceMuted = const Color(0xFFF3F4F6),
    Color border = const Color(0xFFE5E7EB),
    Color text = const Color(0xFF202020),
    Color textMuted = const Color(0xFF606060),
    Color textFaint = const Color(0xFF757575),
    Color success = const Color(0xFF15803D),
    Color warning = const Color(0xFFB45309),
    Color danger = const Color(0xFFDC2626),
    Color info = const Color(0xFF0369A1),
  }) => AppPalette(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: primary.readableText,
    secondary: secondary ?? primary,
    onSecondary: (secondary ?? primary).readableText,
    background: background,
    surface: surface,
    surfaceMuted: surfaceMuted,
    border: border,
    text: text,
    textMuted: textMuted,
    textFaint: textFaint,
    success: success,
    warning: warning,
    danger: danger,
    info: info,
  );

  /// A brand color that is too dark for a dark background becomes lighter, but
  /// keeps its hue.
  factory AppPalette.dark({
    required Color primary,
    Color? secondary,
    Color background = const Color(0xFF0F1115),
    Color surface = const Color(0xFF181B20),
    Color surfaceMuted = const Color(0xFF242830),
    Color border = const Color(0xFF313640),
    Color text = const Color(0xFFF2F3F5),
    Color textMuted = const Color(0xFFB6BBC5),
    Color textFaint = const Color(0xFF959CA8),
    Color success = const Color(0xFF4ADE80),
    Color warning = const Color(0xFFFBBF24),
    Color danger = const Color(0xFFF87171),
    Color info = const Color(0xFF38BDF8),
  }) {
    final brand = primary.readableOn(surface);
    final second = (secondary ?? primary).readableOn(surface);
    return AppPalette(
      brightness: Brightness.dark,
      primary: brand,
      onPrimary: brand.readableText,
      secondary: second,
      onSecondary: second.readableText,
      background: background,
      surface: surface,
      surfaceMuted: surfaceMuted,
      border: border,
      text: text,
      textMuted: textMuted,
      textFaint: textFaint,
      success: success,
      warning: warning,
      danger: danger,
      info: info,
    );
  }

  final Brightness brightness;

  /// The brand: main buttons, selected items, links.
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  /// A second brand color for accents.
  final Color secondary;
  final Color onSecondary;

  /// The page.
  final Color background;

  /// What lies on the page: cards, sheets, bars, dialogs.
  final Color surface;

  /// Quiet areas: input fields, unselected chips, placeholders.
  final Color surfaceMuted;
  final Color border;

  /// Normal text.
  final Color text;

  /// Less important text.
  final Color textMuted;

  /// Hints and disabled text. Still readable, see docs/theming.md.
  final Color textFaint;

  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  bool get isDark => brightness == Brightness.dark;

  /// A quiet background in the tone of [color], for badges and banners. Text in
  /// the full [color] is readable on it.
  Color soft(Color color) =>
      Color.alphaBlend(color.withValues(alpha: isDark ? 0.18 : 0.1), surface);

  @override
  AppPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
  }) => AppPalette(
    brightness: brightness,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    secondary: secondary ?? this.secondary,
    onSecondary: onSecondary ?? this.onSecondary,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    border: border ?? this.border,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textFaint: textFaint ?? this.textFaint,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    info: info ?? this.info,
  );

  /// Lets the colors fade when the theme changes.
  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      secondary: mix(secondary, other.secondary),
      onSecondary: mix(onSecondary, other.onSecondary),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      border: mix(border, other.border),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      textFaint: mix(textFaint, other.textFaint),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      danger: mix(danger, other.danger),
      info: mix(info, other.info),
    );
  }
}
