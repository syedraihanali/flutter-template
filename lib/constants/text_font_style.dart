import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../gen/colors.gen.dart';
import '../gen/fonts.gen.dart';

/// Naming: textStyle(size)c(COLOR)(Font)(weight)
class TextFontStyle {
  TextFontStyle._();

  static final textStyle28c202020DMSans600 = TextStyle(
    fontFamily: FontFamily.dMSans,
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.c202020,
    fontSize: 28.sp,
    fontWeight: FontWeight.w600,
  );

  static final textStyle18c202020DMSans600 = TextStyle(
    fontFamily: FontFamily.dMSans,
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.c202020,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
  );

  static final textStyle16cFFFFFFDMSans600 = TextStyle(
    fontFamily: FontFamily.dMSans,
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.cFFFFFF,
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
  );

  static final textStyle14c202020DMSans600 = TextStyle(
    fontFamily: FontFamily.dMSans,
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.c202020,
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
  );

  static final textStyle14c202020DMSans400 = TextStyle(
    fontFamily: FontFamily.dMSans,
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.c202020,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
  );

  static final textStyle14c606060DMSans400 = TextStyle(
    fontFamily: FontFamily.dMSans,
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.c606060,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
  );

  static final textStyle14c949494DMSans400 = TextStyle(
    fontFamily: FontFamily.dMSans,
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.c949494,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
  );
}
