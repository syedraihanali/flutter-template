import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import 'motion.dart';

/// Becomes a little smaller while a finger is on it. For cards and pictures
/// that can be tapped.
class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  /// What a screen reader says. Needed when [child] has no text.
  final String? semanticLabel;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _isPressed = false;

  void _set({required bool isPressed}) {
    if (_isPressed != isPressed) setState(() => _isPressed = isPressed);
  }

  @override
  Widget build(BuildContext context) {
    final isActive = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: isActive,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onTapDown: isActive ? (_) => _set(isPressed: true) : null,
        onTapUp: (_) => _set(isPressed: false),
        onTapCancel: () => _set(isPressed: false),
        child: AnimatedScale(
          scale: _isPressed && !MediaQuery.disableAnimationsOf(context)
              ? widget.scale
              : 1,
          duration: Motion.fast,
          curve: Motion.enter,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Shakes sideways whenever [trigger] changes. For a wrong code or password:
/// `Shake(trigger: _failedAttempts, child: ...)`.
class Shake extends StatefulWidget {
  const Shake({required this.trigger, required this.child, super.key});

  final Object trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger == widget.trigger) return;
    unawaited(Haptics.error());
    if (!MediaQuery.disableAnimationsOf(context)) {
      unawaited(_controller.forward(from: 0));
    }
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
    builder: (_, child) {
      final t = _controller.value;
      return Transform.translate(
        offset: Offset(sin(t * pi * 6) * 9 * (1 - t), 0),
        child: child,
      );
    },
  );
}

/// Counts from the old number to the new one.
class CountUp extends StatelessWidget {
  const CountUp({
    required this.value,
    this.from,
    this.format,
    this.style,
    this.duration = Motion.slow,
    super.key,
  });

  final num value;

  /// Where it starts when it appears. Null shows [value] at once and only counts
  /// later changes.
  final num? from;

  /// How the number is written, such as `(n) => '${n.round()} XP'`.
  final String Function(double value)? format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    String write(double number) => format?.call(number) ?? '${number.round()}';
    return Semantics(
      label: write(value.toDouble()),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: from?.toDouble(), end: value.toDouble()),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : duration,
        curve: Motion.enter,
        builder: (_, number, _) => Text(write(number), style: style),
      ),
    );
  }
}
