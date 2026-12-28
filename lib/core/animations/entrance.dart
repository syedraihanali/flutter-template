import 'dart:async';

import 'package:flutter/widgets.dart';

import 'motion.dart';

/// Lets a widget fade and slide in when it appears for the first time.
///
/// In a list pass the [index], and the items follow each other:
///
/// ```dart
/// itemBuilder: (context, index) => Entrance(index: index, child: ...),
/// ```
class Entrance extends StatefulWidget {
  const Entrance({
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
    this.duration = Motion.medium,
    this.from = const Offset(0, 16),
    this.scale = 1,
    super.key,
  });

  final Widget child;

  /// The place in a list. Only the first items wait, so scrolling stays fast.
  final int index;
  final Duration delay;
  final Duration duration;

  /// Where it starts, in pixels from its place.
  final Offset from;

  /// How big it starts. 0.8 with [Motion.bounce] looks playful.
  final double scale;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Motion.enter,
  );
  Timer? _timer;
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    final wait = widget.delay + Motion.stagger * widget.index.clamp(0, 10);
    if (wait == Duration.zero) {
      unawaited(_controller.forward());
    } else {
      _timer = Timer(wait, _controller.forward);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    child: widget.child,
    builder: (_, child) {
      final rest = 1 - _progress.value;
      return Opacity(
        opacity: _progress.value.clamp(0, 1),
        child: Transform.translate(
          offset: widget.from * rest,
          child: Transform.scale(
            scale: 1 - (1 - widget.scale) * rest,
            child: child,
          ),
        ),
      );
    },
  );
}

/// Fades from one child to another. Give every child its own `key`.
class FadeSwitch extends StatelessWidget {
  const FadeSwitch({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Motion.medium,
    switchInCurve: Motion.enter,
    switchOutCurve: Motion.exit,
    child: child,
  );
}

/// Opens and closes a part of a page, such as details or an error.
class ExpandArea extends StatelessWidget {
  const ExpandArea({required this.isOpen, required this.child, super.key});

  final bool isOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Motion.medium,
    curve: Motion.move,
    alignment: Alignment.topCenter,
    child: isOpen ? child : const SizedBox(width: double.infinity),
  );
}
