import 'dart:async';

import '../../../core/core.dart';
import '../../../shared/location/location_service.dart';
import '../model/tracking.dart';
import 'tracking_controller.dart';

/// Sends where this phone is, for example the one of the courier. The state is
/// the id of the tracking, or null when nothing is shared.
///
/// Tell the user while it runs, and stop it when the work is done.
final positionSharingProvider = NotifierProvider<PositionSharing, String?>(
  PositionSharing.new,
);

class PositionSharing extends Notifier<String?> {
  static const int _everyMeters = 15;

  /// A car at full speed would send more than anybody can see.
  static const Duration _pause = Duration(seconds: 2);

  StreamSubscription<DevicePosition>? _positions;

  @override
  String? build() {
    ref.onDispose(() => _positions?.cancel());
    return null;
  }

  /// Throws a [Failure] when the user does not allow it.
  Future<void> start(String id) async {
    await stop();
    final location = ref.read(locationServiceProvider);
    final throttler = Throttler(_pause);
    _send(id, await location.current(isPrecise: true));
    if (!ref.mounted) return;
    state = id;
    _positions = location
        .watch(everyMeters: _everyMeters)
        .listen(
          (position) => throttler.run(() => _send(id, position)),
          onError: (Object error, StackTrace stackTrace) {
            ErrorReporting.report(error, stackTrace, reason: 'Position lost');
            unawaited(stop());
          },
        );
  }

  Future<void> stop() async {
    state = null;
    final positions = _positions;
    _positions = null;
    await positions?.cancel();
  }

  void _send(String id, DevicePosition position) => ref
      .read(liveProvider.notifier)
      .send(
        'moved',
        channel: trackingChannel(id),
        data: TrackedPosition(
          position.point,
          heading: position.heading,
          at: clock.now(),
        ).toJson(),
      );
}
