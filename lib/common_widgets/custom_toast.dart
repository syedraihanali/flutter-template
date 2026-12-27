import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';
import '../gen/colors.gen.dart';
import '../helpers/navigation_service.dart';

/// Short message at the bottom. API errors already show one, see rx_base.dart.
void customToastMessage(String title, String description) {
  final BuildContext? context = NavigationService.context;
  if (context == null) return; // the app is not on screen yet

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextFontStyle.textStyle16cFFFFFFDMSans600),
            Text(
              description,
              style: TextFontStyle.textStyle14c202020DMSans400
                  .copyWith(color: AppColors.cFFFFFF),
            ),
          ],
        ),
        backgroundColor: AppColors.c202020,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.r),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
}
