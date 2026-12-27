import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'constants/app_constants.dart';
import 'constants/text_font_style.dart';
import 'gen/colors.gen.dart';
import 'helpers/ui_helpers.dart';

/// Start screen of the template. Replace it with the first real screen.
final class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(UIHelper.kDefaulutPadding()),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.flutter_dash,
                  size: 88.sp,
                  color: AppColors.allPrimaryColor,
                ),
                UIHelper.verticalSpace(24.h),
                Text(
                  kAppName,
                  textAlign: TextAlign.center,
                  style: TextFontStyle.textStyle28c202020DMSans600,
                ),
                UIHelper.verticalSpace(8.h),
                Text(
                  "This is a template",
                  textAlign: TextAlign.center,
                  style: TextFontStyle.textStyle14c606060DMSans400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
