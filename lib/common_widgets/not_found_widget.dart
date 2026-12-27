import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import '../gen/assets.gen.dart';
import '../helpers/ui_helpers.dart';
import 'custom_button.dart';

/// Failed state of a screen or a section.
class NotFoundWidget extends StatelessWidget {
  const NotFoundWidget({super.key, this.onRetry, this.size});

  final VoidCallback? onRetry;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final double side = size ?? 220.sp;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(Assets.lottie.notFound, width: side, height: side),
            if (onRetry != null) ...[
              UIHelper.verticalSpace(16.h),
              CustomButton(
                title: 'Try again',
                width: 140.w,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
