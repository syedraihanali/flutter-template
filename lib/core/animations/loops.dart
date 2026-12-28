import 'dart:math';

import 'package:flutter/widgets.dart';

import '../ui/context_extensions.dart';
import '../ui/scale.dart';

/// Runs a [builder] again and again with a value from 0 to 1.
///
/// It stops while the widget is not visible and stands still when the user
/// wants less motion, so it is safe to leave it on a page.
class LoopBuilder extends StatefulWidget {
  const LoopBuilder({
    required this.duration,
    required this.builder,
    this.isActive = true,
    this.child,
    super.key,
  });

  final Duration duration;
  final bool isActive;
  final Widget? child;
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  @override
  State<LoopBuilder> createState() => _LoopBuilderState();
}

class _LoopBuilderState extends State<LoopBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  void _update() {
    final shouldRun =
        widget.isActive && !MediaQuery.disableAnimationsOf(context);
    if (shouldRun == _controller.isAnimating) return;
    if (shouldRun) {
      _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(LoopBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) =>
        widget.builder(context, _controller.value, child),
  );
}

/// A gray area with a light that moves over it, where content will appear.
///
/// ```dart
/// Skeleton(width: 120.w, height: 14.h)
/// const Skeleton.circle(size: 48)
/// ```
class Skeleton extends StatelessWidget {
  const Skeleton({this.width, this.height = 16, super.key}) : _isCircle = false;

  const Skeleton.circle({required double size, super.key})
    : width = size,
      height = size,
      _isCircle = true;

  final double? width;
  final double height;
  final bool _isCircle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = Color.lerp(colors.surfaceMuted, colors.textFaint, 0.16)!;
    return ExcludeSemantics(
      child: LoopBuilder(
        duration: const Duration(milliseconds: 1400),
        builder: (_, value, _) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: _isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: _isCircle ? null : context.corners.small,
            gradient: LinearGradient(
              begin: Alignment(value * 4 - 3, 0),
              end: Alignment(value * 4 - 1, 0),
              colors: [colors.surfaceMuted, light, colors.surfaceMuted],
            ),
          ),
        ),
      ),
    );
  }
}

/// A typical list while it loads: a picture and two lines, several times.
class SkeletonList extends StatelessWidget {
  const SkeletonList({this.count = 6, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => ListView.separated(
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.all(16.w),
    itemCount: count,
    separatorBuilder: (_, _) => SizedBox(height: 20.h),
    itemBuilder: (_, index) => Row(
      children: [
        Skeleton.circle(size: 44.r),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Skeleton(width: (index.isEven ? 180 : 140).w, height: 14.h),
              SizedBox(height: 8.h),
              Skeleton(width: (index.isEven ? 110 : 150).w, height: 12.h),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Grows and shrinks slowly. For something that is live or waits for a tap.
class Pulse extends StatelessWidget {
  const Pulse({
    required this.child,
    this.isActive = true,
    this.strength = 0.06,
    super.key,
  });

  final Widget child;
  final bool isActive;

  /// How much bigger it gets: 0.06 is 6 %.
  final double strength;

  @override
  Widget build(BuildContext context) => LoopBuilder(
    duration: const Duration(milliseconds: 1600),
    isActive: isActive,
    child: child,
    builder: (_, value, child) => Transform.scale(
      scale: 1 + strength * (1 - cos(value * 2 * pi)) / 2,
      child: child,
    ),
  );
}

/// Rings that spread behind a picture. For a ringing call or a live position.
class RippleRings extends StatelessWidget {
  const RippleRings({
    required this.child,
    this.color,
    this.isActive = true,
    this.spread = 40,
    super.key,
  });

  final Widget child;
  final Color? color;
  final bool isActive;

  /// How far the rings go outside of [child], in pixels.
  final double spread;

  @override
  Widget build(BuildContext context) => LoopBuilder(
    duration: const Duration(milliseconds: 2400),
    isActive: isActive,
    child: child,
    builder: (context, value, child) => CustomPaint(
      painter: isActive
          ? _RingPainter(value, color ?? context.colors.primary, spread)
          : null,
      child: child,
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.spread);

  final double value;
  final Color color;
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    for (var ring = 0; ring < 3; ring++) {
      final t = (value + ring / 3) % 1;
      canvas.drawCircle(
        size.center(Offset.zero),
        size.shortestSide / 2 + spread * t,
        Paint()..color = color.withValues(alpha: 0.28 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.value != value;
}

/// Three dots that jump one after the other: somebody is typing.
class TypingDots extends StatelessWidget {
  const TypingDots({this.color, this.size = 7, super.key});

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dotColor = color ?? context.colors.textFaint;
    return LoopBuilder(
      duration: const Duration(milliseconds: 1200),
      builder: (_, value, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var dot = 0; dot < 3; dot++)
            Transform.translate(
              offset: Offset(0, -size * 0.6 * _jump(value - dot * 0.15)),
              child: Container(
                width: size,
                height: size,
                margin: EdgeInsets.symmetric(horizontal: size * 0.25),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _jump(double t) => t < 0 || t > 0.4 ? 0 : sin(t / 0.4 * pi);
}
