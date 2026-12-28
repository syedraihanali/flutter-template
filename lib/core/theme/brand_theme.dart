import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// The look of the app: colors, font and corners. The looks of this project are
/// listed in `lib/app/brand.dart`.
///
/// One color is enough. Light and dark mode are made from it:
///
/// ```dart
/// BrandTheme(id: 'blue', name: 'Blue', primary: Color(0xFF2563EB))
/// ```
///
/// For full control pass [light] and [dark] palettes.
@immutable
final class BrandTheme {
  const BrandTheme({
    required this.id,
    required this.name,
    required this.primary,
    this.secondary,
    this.light,
    this.dark,
    this.fontFamily,
    this.corners = 12,
    this.hasPillButtons = false,
    this.extensions,
  });

  /// Saved on the device when the user chooses this look. Do not change it
  /// later.
  final String id;

  /// Shown on the settings page.
  final String name;

  final Color primary;
  final Color? secondary;

  /// Changes the light colors: `light: (colors) => colors.copyWith(...)`.
  final AppPalette Function(AppPalette colors)? light;

  /// Changes the dark colors: `dark: (colors) => colors.copyWith(...)`.
  final AppPalette Function(AppPalette colors)? dark;

  /// A name from `FontFamily`. Null uses the font of the phone.
  final String? fontFamily;

  /// How round everything is, in pixels: 0 is square, 12 is normal, 20 is very
  /// round.
  final double corners;

  /// Buttons with completely round ends.
  final bool hasPillButtons;

  /// More values of your own that change with the theme, see docs/theming.md.
  final List<ThemeExtension<dynamic>> Function(Brightness brightness)?
  extensions;

  AppPalette palette(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark
        ? AppPalette.dark(primary: primary, secondary: secondary)
        : AppPalette.light(primary: primary, secondary: secondary);
    return (isDark ? dark : light)?.call(colors) ?? colors;
  }
}

/// How round the corners are. Use it through `context.corners`:
/// `BoxDecoration(borderRadius: context.corners.card)`.
@immutable
class AppCorners extends ThemeExtension<AppCorners> {
  const AppCorners({required this.base, this.hasPillButtons = false});

  final double base;
  final bool hasPillButtons;

  /// Tags, checkboxes and small images.
  BorderRadius get small => BorderRadius.circular(base * 0.6);

  /// Buttons.
  BorderRadius get button => BorderRadius.circular(hasPillButtons ? 100 : base);

  /// Input fields.
  BorderRadius get input => BorderRadius.circular(base);

  /// Cards and pictures.
  BorderRadius get card => BorderRadius.circular(base * 1.25);

  /// Dialogs and sheets.
  BorderRadius get sheet => BorderRadius.circular(base * 2);

  @override
  AppCorners copyWith({double? base, bool? hasPillButtons}) => AppCorners(
    base: base ?? this.base,
    hasPillButtons: hasPillButtons ?? this.hasPillButtons,
  );

  @override
  AppCorners lerp(AppCorners? other, double t) => other == null
      ? this
      : AppCorners(
          base: base + (other.base - base) * t,
          hasPillButtons: t < 0.5 ? hasPillButtons : other.hasPillButtons,
        );
}
