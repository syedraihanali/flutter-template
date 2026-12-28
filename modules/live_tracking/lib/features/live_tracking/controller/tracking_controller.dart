import 'dart:async';

import '../../../core/core.dart';
import '../model/tracking.dart';

/// The channel both sides use.
String trackingChannel(String id) => 'tracking-$id';

/// Something that is on its way. It moves by itself while a page watches it.
final trackingProvider = AsyncNotifierProvider.autoDispose
    .family<TrackingController, Tracking, String>(TrackingController.new);

class TrackingController extends AsyncNotifier<Tracking> {
  TrackingController(this.id);

  final String id;

  @override
  Future<Tracking> build() {
    final positions = ref
        .watch(liveProvider.notifier)
        .channel(trackingChannel(id))
        .where((message) => message.event == 'moved')
        .listen((message) => _move(TrackedPosition.fromJson(message.data)));
    ref
      ..onDispose(positions.cancel)
      // Positions got lost while there was no connection.
      ..listen(liveProvider, (before, now) {
        if (before != null && now == LiveState.on) unawaited(refresh());
      });
    return _load();
  }

  Future<Tracking> _load() async {
    final json = await ref.read(apiClientProvider).get('/trackings/$id');
    return Tracking.fromJson(json.getMapOrNull('data') ?? json);
  }

  Future<void> refresh() async {
    try {
      final tracking = await _load();
      if (!ref.mounted) return;
      final last = state.value?.position;
      state = AsyncData(tracking);
      // A live message may have been faster than the answer.
      if (last != null) _move(last);
    } on Failure catch (failure, stackTrace) {
      // The map with the old position is better than an error.
      if (ref.mounted && !state.hasValue) {
        state = AsyncError(failure, stackTrace);
      }
    }
  }

  void _move(TrackedPosition position) {
    final tracking = state.value;
    if (tracking == null) return;
    // They may arrive in the wrong order.
    final last = tracking.position?.at;
    if (last != null && position.at.isBefore(last)) return;
    state = AsyncData(tracking.movedTo(position));
  }
}
