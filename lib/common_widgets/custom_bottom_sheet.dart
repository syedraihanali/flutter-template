import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';
import '../gen/colors.gen.dart';
import '../helpers/ui_helpers.dart';

/// Rounded bottom sheet with a handle and an optional title. It scrolls when
/// the content is tall and stays above the keyboard.
Future<T?> showCustomBottomSheet<T>({
  required BuildContext context,
  required Widget child,
  String? title,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.cFFFFFF,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        12.h,
        20.w,
        20.h +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.cE8E8E8,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          UIHelper.verticalSpace(16.h),
          if (title != null) ...[
            Text(title, style: TextFontStyle.textStyle18c202020DMSans600),
            UIHelper.verticalSpace(16.h),
          ],
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    ),
  );
}
