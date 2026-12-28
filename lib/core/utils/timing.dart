import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';

/// Runs the last of many fast calls, after a pause. For search fields and
/// autosave.
///
/// ```dart
/// final _debouncer = Debouncer(const Duration(milliseconds: 300));
/// onChanged: (text) => _debouncer.run(() => search(text)),
/// // in dispose(): _debouncer.cancel();
/// ```
final class Debouncer {
  Debouncer(this.pause);

  final Duration pause;
  Timer? _timer;

  bool get isWaiting => _timer?.isActive ?? false;

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(pause, action);
  }

  void cancel() => _timer?.cancel();
}

/// Runs the first of many fast calls and ignores the others for a while. For
/// buttons that must not fire twice, and for scroll or location updates.
final class Throttler {
  Throttler(this.pause);

  final Duration pause;
  DateTime? _last;

  /// True when [action] ran.
  bool run(void Function() action) {
    final now = clock.now();
    final last = _last;
    if (last != null && now.difference(last) < pause) return false;
    _last = now;
    action();
    return true;
  }

  void reset() => _last = null;
}

/// How long to wait before each new attempt: 1 s, 2 s, 4 s, ... up to [max].
///
/// Every delay is changed a little by chance, so that thousands of phones do
/// not come back at the same second after a server was down.
final class Backoff {
  const Backoff({
    this.first = const Duration(seconds: 1),
    this.max = const Duration(minutes: 5),
    this.jitter = 0.2,
  });

  final Duration first;
  final Duration max;

  /// How much a delay may differ from its normal length: 0.2 is ±20 %.
  final double jitter;

  /// The delay after [attempt] failures, starting with 1.
  Duration delay(int attempt, {Random? random}) {
    final doubled =
        first.inMilliseconds * pow(2, (attempt - 1).clamp(0, 30)).toDouble();
    final normal = min(doubled, max.inMilliseconds.toDouble());
    final chance = (random ?? Random()).nextDouble() * 2 - 1;
    return Duration(milliseconds: (normal * (1 + chance * jitter)).round());
  }
}

/// Runs [job] again when it fails, at most [attempts] times in total.
///
/// [when] decides which errors are worth another try. Without it every
/// exception is, but never an `Error`, which is a mistake in the code.
Future<T> retry<T>(
  Future<T> Function() job, {
  int attempts = 3,
  Backoff backoff = const Backoff(),
  bool Function(Object error)? when,
}) async {
  for (var attempt = 1; ; attempt++) {
    try {
      return await job();
    } catch (error) {
      final isWorthIt = when?.call(error) ?? error is Exception;
      if (attempt >= attempts || !isWorthIt) rethrow;
      await Future<void>.delayed(backoff.delay(attempt));
    }
  }
}
