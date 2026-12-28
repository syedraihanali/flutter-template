import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';

/// Counts down to a time and builds the widget again every second.
///
/// ```dart
/// Countdown(
///   until: _canResendAt,
///   builder: (context, left) => AppButton(
///     label: left == Duration.zero ? l10n.resend : left.clockText,
///     onPressed: left == Duration.zero ? _resend : null,
///   ),
/// )
/// ```
///
/// It reads the clock instead of counting, so it is right again after the app
/// was in the background.
class Countdown extends StatefulWidget {
  const Countdown({
    required this.until,
    required this.builder,
    this.onDone,
    super.key,
  });

  final DateTime until;

  /// `left` is never negative.
  final Widget Function(BuildContext context, Duration left) builder;
  final VoidCallback? onDone;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _timer;

  /// Full seconds, so it starts with 0:30 and not with 0:29.
  Duration get _left {
    final left = widget.until.difference(clock.now()).inMilliseconds;
    return left <= 0 ? Duration.zero : Duration(seconds: (left / 1000).ceil());
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(Countdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.until != widget.until) _start();
  }

  void _start() {
    _timer?.cancel();
    if (_left == Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
      if (_left == Duration.zero) {
        timer.cancel();
        widget.onDone?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _left);
}
