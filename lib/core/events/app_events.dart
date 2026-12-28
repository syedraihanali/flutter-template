import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/log.dart';

/// Something the user did, such as `task_completed`.
@immutable
final class AppEvent {
  const AppEvent(this.name, [this.data = const {}]);

  /// Lowercase words with underscores, because analytics services expect it.
  final String name;

  /// Small facts about the event. Nothing personal.
  final Map<String, Object> data;

  @override
  String toString() => data.isEmpty ? name : '$name $data';
}

/// Tells other parts of the app that something happened.
///
/// Features do not know each other. The tasks feature only says
/// `ref.read(eventsProvider).emit('task_completed')`. Gamification gives points
/// for it and analytics counts it, or nobody listens.
final class AppEvents {
  final StreamController<AppEvent> _controller = StreamController.broadcast();

  Stream<AppEvent> get stream => _controller.stream;

  Stream<AppEvent> on(String name) =>
      stream.where((event) => event.name == name);

  void emit(String name, [Map<String, Object> data = const {}]) {
    if (_controller.isClosed) return;
    final event = AppEvent(name, data);
    Log.d('$event', tag: 'event');
    _controller.add(event);
  }

  void dispose() => unawaited(_controller.close());
}

final eventsProvider = Provider<AppEvents>((ref) {
  final events = AppEvents();
  ref.onDispose(events.dispose);
  return events;
});
