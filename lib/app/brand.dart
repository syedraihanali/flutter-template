import '../core/theme/brand_theme.dart';
import '../gen/colors.gen.dart';
import '../gen/fonts.gen.dart';

/// The looks of the app. The first one is the default.
///
/// With more than one the user can choose on the settings page. Light and dark
/// mode are made from [BrandTheme.primary]. Guide: docs/theming.md
const appThemes = [
  BrandTheme(
    id: 'main',
    name: 'Blue',
    primary: AppColors.primary,
    fontFamily: FontFamily.dMSans,
  ),
];
