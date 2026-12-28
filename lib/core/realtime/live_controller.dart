import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_setup.dart';
import '../auth/session.dart';
import '../logging/log.dart';
import '../network/connectivity.dart';
import '../network/json.dart';
import '../services/app_lifecycle.dart';
import '../utils/timing.dart';
import 'socket_connection.dart';

/// Something that happened on the server right now.
@immutable
final class LiveMessage {
  const LiveMessage(this.event, {this.data = const {}, this.channel});

  /// `{"event": "moved", "channel": "order-7", "data": {...}}`
  factory LiveMessage.fromJson(Json json) => LiveMessage(
    json.getString('event', or: json.getString('type')),
    channel: json.getStringOrNull('channel'),
    data: json.getMapOrNull('data') ?? json,
  );

  final String event;

  /// The topic it belongs to, such as one chat or one order.
  final String? channel;
  final Json data;

  Json toJson() => {'event': event, 'channel': ?channel, 'data': data};
}

enum LiveState { off, connecting, on }

/// Data that arrives the moment it happens: chat, live tracking, prices,
/// "is typing".
///
/// ```dart
/// final positionProvider = StreamProvider.family<GeoPoint, String>(
///   (ref, orderId) => ref
///       .watch(liveProvider.notifier)
///       .channel('order-$orderId')
///       .where((message) => message.event == 'moved')
///       .map((message) => ...),
/// );
/// ```
///
/// The connection opens with the first listener and closes with the last. It
/// comes back by itself after a break, and then joins all channels again. While
/// the app is in the background it is closed, use push messages there.
///
/// The state tells whether it is connected. The address is `SOCKET_URL`,
/// without it nothing ever arrives.
final liveProvider = NotifierProvider<LiveController, LiveState>(
  LiveController.new,
);

class LiveController extends Notifier<LiveState> {
  static const Backoff _backoff = Backoff(max: Duration(seconds: 30));

  /// Mobile networks close a silent connection without telling anyone. So the
  /// app says something every now and then, and expects an answer.
  static const Duration _heartbeat = Duration(seconds: 25);
  static const Duration _answerTime = Duration(seconds: 10);

  /// Messages sent without a connection wait here. More are dropped, the oldest
  /// first.
  static const int _maxWaiting = 50;

  final StreamController<LiveMessage> _messages = StreamController.broadcast();
  final Map<String, int> _channels = {};
  final Queue<LiveMessage> _waiting = Queue();

  SocketConnection? _connection;
  StreamSubscription<String>? _subscription;
  Timer? _reconnect;
  Timer? _ping;
  Timer? _silence;
  int _listeners = 0;
  int _failures = 0;

  /// Changes with every connection, so late events of an old one are ignored.
  int _round = 0;

  @override
  LiveState build() {
    ref
      ..onDispose(() {
        _close();
        unawaited(_messages.close());
      })
      // The server has to know the new user.
      ..listen(sessionProvider.select((s) => s.userId), (_, _) => _restart())
      ..listen(onlineProvider, (_, isOnline) => _restart())
      ..listen(appLifecycleProvider, (_, state) {
        if (state == AppLifecycleState.paused) _close();
        if (state == AppLifecycleState.resumed) _open();
      });
    return LiveState.off;
  }

  /// Every message, whatever its channel.
  Stream<LiveMessage> get messages => _listen(null);

  /// The messages of one topic. The server only sends them after the app has
  /// asked for the topic, which happens here.
  Stream<LiveMessage> channel(String name) =>
      _listen(name).where((message) => message.channel == name);

  /// Sends something that is not stored, such as "is typing". Everything that
  /// must not get lost belongs into the `Outbox`.
  void send(String event, {Json data = const {}, String? channel}) {
    final message = LiveMessage(event, data: data, channel: channel);
    if (state == LiveState.on) {
      _connection?.send(jsonEncode(message.toJson()));
      return;
    }
    _waiting.add(message);
    if (_waiting.length > _maxWaiting) _waiting.removeFirst();
    _open();
  }

  Stream<LiveMessage> _listen(String? channel) {
    late final StreamController<LiveMessage> controller;
    StreamSubscription<LiveMessage>? subscription;
    controller = StreamController(
      onListen: () {
        subscription = _messages.stream.listen(controller.add);
        _soon(() {
          _listeners++;
          if (channel != null) _join(channel);
          _open();
        });
      },
      onCancel: () {
        unawaited(subscription?.cancel());
        unawaited(controller.close());
        _soon(() {
          _listeners--;
          if (channel != null) _leave(channel);
          if (_listeners == 0) _close();
        });
      },
    );
    return controller.stream;
  }

  /// Providers start and stop listening while they are built or removed. At
  /// that moment Riverpod does not allow this one to change.
  void _soon(void Function() job) => scheduleMicrotask(() {
    if (ref.mounted) job();
  });

  void _join(String channel) {
    final count = _channels.update(channel, (n) => n + 1, ifAbsent: () => 1);
    if (count == 1 && state == LiveState.on) _sendJoin(channel);
  }

  void _leave(String channel) {
    final count = (_channels[channel] ?? 1) - 1;
    if (count > 0) {
      _channels[channel] = count;
      return;
    }
    _channels.remove(channel);
    if (state == LiveState.on) {
      _connection?.send(
        jsonEncode(LiveMessage('leave', channel: channel).toJson()),
      );
    }
  }

  void _sendJoin(String channel) => _connection?.send(
    jsonEncode(LiveMessage('join', channel: channel).toJson()),
  );

  void _restart() {
    _close();
    _failures = 0;
    _open();
  }

  void _open() {
    if (!ref.mounted || state != LiveState.off) return;
    if (_listeners == 0 && _waiting.isEmpty) return;
    if (ref.read(appLifecycleProvider) == AppLifecycleState.paused) return;
    final address = ref.read(appSetupProvider).config.socketUrl;
    if (address.isEmpty || !ref.read(onlineProvider)) return;
    _reconnect?.cancel();
    unawaited(_connect(Uri.parse(address), ++_round));
  }

  Future<void> _connect(Uri address, int round) async {
    state = LiveState.connecting;
    final token = ref.read(sessionProvider).tokens?.accessToken;
    try {
      final connection = await ref.read(socketConnectorProvider)(address, {
        if (token != null) 'Authorization': 'Bearer $token',
      });
      if (round != _round || !ref.mounted) {
        await connection.close();
        return;
      }
      _connection = connection;
      _subscription = connection.messages.listen(
        _receive,
        onError: (Object error) => _lost(round, error),
        onDone: () => _lost(round, null),
      );
      state = LiveState.on;
      _failures = 0;
      _channels.keys.forEach(_sendJoin);
      while (_waiting.isNotEmpty) {
        connection.send(jsonEncode(_waiting.removeFirst().toJson()));
      }
      _ping = Timer.periodic(_heartbeat, (_) => _sayHello(round));
      Log.i('Connected', tag: 'live');
    } catch (error) {
      _lost(round, error);
    }
  }

  void _receive(String text) {
    _silence?.cancel();
    final LiveMessage message;
    try {
      final json = jsonDecode(text);
      if (json is! Map) return;
      message = LiveMessage.fromJson(Json.from(json));
    } catch (error) {
      Log.w('Strange message', tag: 'live', error: error);
      return;
    }
    if (message.event != 'pong') _messages.add(message);
  }

  void _sayHello(int round) {
    _connection?.send(jsonEncode(const LiveMessage('ping').toJson()));
    _silence?.cancel();
    _silence = Timer(_answerTime, () => _lost(round, 'no answer'));
  }

  void _lost(int round, Object? reason) {
    if (round != _round || !ref.mounted) return;
    Log.w('Connection lost', tag: 'live', error: reason);
    _close();
    _reconnect = Timer(_backoff.delay(++_failures), _open);
  }

  void _close() {
    _round++;
    _reconnect?.cancel();
    _ping?.cancel();
    _silence?.cancel();
    unawaited(_subscription?.cancel());
    unawaited(_connection?.close());
    _subscription = null;
    _connection = null;
    if (ref.mounted) state = LiveState.off;
  }
}
