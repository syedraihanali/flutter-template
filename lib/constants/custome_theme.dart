import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../gen/colors.gen.dart';
import '../gen/fonts.gen.dart';
import 'text_font_style.dart';

/// Everything here follows `allPrimaryColor` in assets/color/colors.xml,
/// so changing that one color rebrands the app.
final class CustomTheme {
  CustomTheme._();

  static ThemeData get mainTheme {
    return ThemeData(
      useMaterial3: false,
      fontFamily: FontFamily.dMSans,
      fontFamilyFallback: const [FontFamily.openSans],
      primaryColor: AppColors.allPrimaryColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.allPrimaryColor,
        primary: AppColors.allPrimaryColor,
        error: AppColors.cF44336,
      ),
      scaffoldBackgroundColor: AppColors.scaffoldColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cFFFFFF,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.cFFFFFF,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        hintStyle: TextFontStyle.textStyle14c949494DMSans400,
        border: _inputBorder(AppColors.cE8E8E8),
        enabledBorder: _inputBorder(AppColors.cE8E8E8),
        focusedBorder: _inputBorder(AppColors.allPrimaryColor),
        errorBorder: _inputBorder(AppColors.cF44336),
        focusedErrorBorder: _inputBorder(AppColors.cF44336),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: color),
      );
}
