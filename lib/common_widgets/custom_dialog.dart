import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';
import '../helpers/ui_helpers.dart';
import 'custom_button.dart';

/// Asks a yes/no question. True only when the user confirms.
///
/// ```dart
/// if (await showConfirmDialog(context: context, title: 'Delete item?')) { }
/// ```
Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  String? message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  Color? confirmColor,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextFontStyle.textStyle18c202020DMSans600,
            ),
            if (message != null) ...[
              UIHelper.verticalSpace(8.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextFontStyle.textStyle14c606060DMSans400,
              ),
            ],
            UIHelper.verticalSpace(24.h),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    title: cancelText,
                    isOutlined: true,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                UIHelper.horizontalSpace(12.w),
                Expanded(
                  child: CustomButton(
                    title: confirmText,
                    backgroundColor: confirmColor,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed ?? false;
}
