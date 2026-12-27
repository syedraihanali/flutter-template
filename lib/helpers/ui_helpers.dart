import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

/// Gaps between widgets: `UIHelper.verticalSpace(16.h)`.
final class UIHelper {
  UIHelper._();

  static Widget horizontalSpace(double width) => SizedBox(width: width);
  static Widget verticalSpace(double height) => SizedBox(height: height);

  static double kDefaulutPadding() => 20.sp;
}
