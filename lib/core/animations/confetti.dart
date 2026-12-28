import 'dart:math';

import 'package:flutter/widgets.dart';

import '../ui/context_extensions.dart';

/// Confetti that flies up once and falls down. For a reward.
///
/// Put it in a `Stack` over the content. It never blocks a tap.
class Confetti extends StatefulWidget {
  const Confetti({
    this.count = 90,
    this.duration = const Duration(milliseconds: 2600),
    this.colors,
    this.onDone,
    super.key,
  });

  final int count;
  final Duration duration;

  /// The colors of the theme when null.
  final List<Color>? colors;
  final VoidCallback? onDone;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  final Random _random = Random();
  late final List<_Piece> _pieces = [
    for (var i = 0; i < widget.count; i++) _Piece(_random),
  ];
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (context.prefersLessMotion) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    } else {
      _controller.forward().whenComplete(_finish);
    }
  }

  void _finish() {
    if (mounted) widget.onDone?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(
            _controller,
            _pieces,
            widget.colors ??
                [
                  palette.primary,
                  palette.success,
                  palette.warning,
                  palette.danger,
                  palette.info,
                ],
          ),
        ),
      ),
    );
  }
}

class _Piece {
  _Piece(Random random)
    : side = random.nextBool() ? -1 : 1,
      angle = random.nextDouble() * 0.9 + 0.25,
      speed = random.nextDouble() * 0.7 + 0.75,
      spin = random.nextDouble() * 14 - 7,
      size = random.nextDouble() * 5 + 6,
      color = random.nextInt(1000),
      delay = random.nextDouble() * 0.12;

  /// -1 starts at the left edge, 1 at the right one.
  final int side;
  final double angle;
  final double speed;
  final double spin;
  final double size;
  final int color;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation, this.pieces, this.colors)
    : super(repaint: animation);

  final Animation<double> animation;
  final List<_Piece> pieces;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final piece in pieces) {
      final t = animation.value - piece.delay;
      if (t <= 0) continue;
      final startX = piece.side < 0 ? 0.0 : size.width;
      final x =
          startX - piece.side * sin(piece.angle) * piece.speed * size.width * t;
      // Up first, then gravity wins.
      final y =
          size.height * 0.75 -
          cos(piece.angle) * piece.speed * size.height * 1.9 * t +
          size.height * 2.1 * t * t;
      if (y > size.height + 20) continue;
      paint.color = colors[piece.color % colors.length].withValues(
        alpha: (1 - animation.value).clamp(0, 0.35) / 0.35,
      );
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * t);
      final flip = cos(piece.spin * t * 2).abs();
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size * 1.6 * max(flip, 0.2),
            ),
            const Radius.circular(1.5),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
