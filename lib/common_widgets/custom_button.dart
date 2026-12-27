import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';
import '../gen/colors.gen.dart';
import '../helpers/ui_helpers.dart';

/// Main button. Filled by default, `isOutlined: true` for the secondary look.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.onPressed,
    required this.title,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.height,
    this.width,
    this.textStyle,
    this.padding,
  });

  /// Null disables the button.
  final VoidCallback? onPressed;
  final String title;
  final bool isLoading;
  final bool isOutlined;

  /// Shown before the title.
  final Widget? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadiusGeometry? borderRadius;
  final double? height;

  /// Full width when null.
  final double? width;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final Color background = backgroundColor ??
        (isOutlined ? AppColors.cFFFFFF : AppColors.allPrimaryColor);
    final Color foreground = foregroundColor ??
        (isOutlined ? AppColors.allPrimaryColor : AppColors.cFFFFFF);

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 50.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.5),
          disabledForegroundColor: foreground.withValues(alpha: 0.5),
          elevation: 0,
          side: isOutlined ? BorderSide(color: foreground) : null,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(12.r),
          ),
          padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w),
        ),
        child: isLoading
            ? SizedBox.square(
                dimension: 20.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2.r,
                  color: foreground,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    icon!,
                    UIHelper.horizontalSpace(8.w),
                  ],
                  Flexible(
                    child: Text(
                      title,
                      style: textStyle ??
                          TextFontStyle.textStyle16cFFFFFFDMSans600
                              .copyWith(color: foreground),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
