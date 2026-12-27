import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import '../gen/assets.gen.dart';

/// Loading state of a screen or a section.
class WaitingWidget extends StatelessWidget {
  const WaitingWidget({super.key, this.size});

  final double? size;

  @override
  Widget build(BuildContext context) {
    final double side = size ?? 220.sp;
    return Center(
      child: Lottie.asset(Assets.lottie.waiting, width: side, height: side),
    );
  }
}
