import 'dart:math';

import 'package:flutter/widgets.dart';

import '../ui/context_extensions.dart';
import 'motion.dart';

/// A ring that fills up. [child] sits in the middle, such as a level or a
/// percentage.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    required this.value,
    this.size = 72,
    this.thickness = 8,
    this.color,
    this.child,
    super.key,
  });

  /// From 0 to 1.
  final double value;
  final double size;
  final double thickness;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      value: '${(value.clamp(0, 1) * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0, 1).toDouble()),
        duration: context.prefersLessMotion ? Duration.zero : Motion.slow,
        curve: Motion.move,
        child: child,
        builder: (_, shown, child) => SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _ProgressRingPainter(
              shown,
              thickness,
              color ?? colors.primary,
              colors.surfaceMuted,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  _ProgressRingPainter(this.value, this.thickness, this.color, this.track);

  final double value;
  final double thickness;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - thickness) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * value,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}

/// A bar that fills up smoothly.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    required this.value,
    this.height = 8,
    this.color,
    super.key,
  });

  /// From 0 to 1.
  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      value: '${(value.clamp(0, 1) * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: ColoredBox(
          color: colors.surfaceMuted,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: AnimatedFractionallySizedBox(
              duration: context.prefersLessMotion ? Duration.zero : Motion.slow,
              curve: Motion.move,
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value.clamp(0, 1).toDouble(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color ?? colors.primary,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
