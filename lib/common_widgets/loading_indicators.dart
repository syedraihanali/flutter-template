import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import '../gen/assets.gen.dart';

/// Content of the blocking loader, see helpers/loading_helper.dart.
Widget loadingIndicatorCircle({required BuildContext context, double? size}) {
  final double side = size ?? 200.sp;
  return Center(
    child: Lottie.asset(Assets.lottie.waiting, height: side, width: side),
  );
}
