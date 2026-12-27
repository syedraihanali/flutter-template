import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';
import '../gen/colors.gen.dart';
import '../helpers/ui_helpers.dart';
import 'custom_button.dart';

/// Empty state. Pass [onActionPressed] to show a button.
class NoDataWidget extends StatelessWidget {
  const NoDataWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.image,
    this.actionText = 'Try again',
    this.onActionPressed,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  /// Replaces the icon.
  final Widget? image;
  final String actionText;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            image ?? Icon(icon, size: 80.sp, color: AppColors.c949494),
            UIHelper.verticalSpace(24.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextFontStyle.textStyle18c202020DMSans600,
            ),
            UIHelper.verticalSpace(8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextFontStyle.textStyle14c606060DMSans400,
            ),
            if (onActionPressed != null) ...[
              UIHelper.verticalSpace(24.h),
              CustomButton(
                title: actionText,
                width: 160.w,
                onPressed: onActionPressed,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NoInternetWidget extends StatelessWidget {
  const NoInternetWidget({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return NoDataWidget(
      title: 'No internet connection',
      subtitle: 'Please check your connection and try again.',
      icon: Icons.wifi_off_outlined,
      onActionPressed: onRetry,
    );
  }
}
