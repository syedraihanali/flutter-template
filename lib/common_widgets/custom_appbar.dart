import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';
import '../gen/colors.gen.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.title,
    this.titleText,
    this.showBackArrow = false,
    this.onBackPressed,
    this.actions,
    this.centerTitle = false,
    this.backgroundColor,
    this.elevation,
    this.leading,
  });

  /// A custom title widget. Wins over [titleText].
  final Widget? title;
  final String? titleText;
  final bool showBackArrow;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;
  final double? elevation;

  /// Any widget before the title, such as a menu icon. Wins over the arrow.
  final Widget? leading;

  @override
  Size get preferredSize => Size.fromHeight(56.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.cFFFFFF,
      elevation: elevation ?? 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leading: leading ?? (showBackArrow ? _buildBackArrow(context) : null),
      title: title ??
          (titleText == null
              ? null
              : Text(
                  titleText!,
                  style: TextFontStyle.textStyle18c202020DMSans600,
                )),
      actions: actions,
    );
  }

  Widget _buildBackArrow(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.arrow_back_ios,
        size: 20.sp,
        color: AppColors.c202020,
      ),
      onPressed: onBackPressed ?? () => Navigator.maybePop(context),
    );
  }
}
