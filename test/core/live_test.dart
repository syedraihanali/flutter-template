import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/auth/auth_tokens.dart';
import 'package:template_flutter/core/auth/session.dart';
import 'package:template_flutter/core/config/app_config.dart';
import 'package:template_flutter/core/realtime/live_controller.dart';
import 'package:template_flutter/core/realtime/socket_connection.dart';

import '../helpers/test_app.dart';

final class FakeConnection implements SocketConnection {
  final StreamController<String> server = StreamController();
  final List<String> sent = [];
  bool isClosed = false;

  void push(Map<String, Object?> message) => server.add(jsonEncode(message));

  /// The sent messages as `event channel`.
  List<String> get log => [
    for (final text in sent)
      if (jsonDecode(text)
          case {'event': final Object event} && final Map<String, dynamic> map)
        [event, ?map['channel']].join(' '),
  ];

  @override
  Stream<String> get messages => server.stream;

  @override
  void send(String message) => sent.add(message);

  @override
  Future<void> close() async => isClosed = true;
}

void main() {
  late List<FakeConnection> connections;
  late List<Map<String, String>> headers;
  late bool isBroken;
  late TestApp app;

  void run(void Function(FakeAsync time) body) => fakeAsync((time) {
    connections = [];
    headers = [];
    isBroken = false;
    app = TestApp(
      config: const AppConfig(socketUrl: 'wss://live.test'),
      overrides: [
        socketConnectorProvider.overrideWithValue((address, sent) async {
          if (isBroken) throw Exception('no answer');
          headers.add(sent);
          connections.add(FakeConnection());
          return connections.last;
        }),
      ],
    );
    app.container.listen(liveProvider, (_, _) {});
    body(time);
  });

  LiveController live() => app.container.read(liveProvider.notifier);
  LiveState state() => app.container.read(liveProvider);

  test('connects with the first listener and closes with the last', () {
    run((time) {
      time.elapse(const Duration(seconds: 1));
      expect(connections, isEmpty);

      final received = <LiveMessage>[];
      final a = live().channel('order-1').listen(received.add);
      final b = live().channel('order-1').listen((_) {});
      time.flushMicrotasks();
      expect(state(), LiveState.on);
      expect(connections.single.log, ['join order-1']);

      connections.single
        ..push({
          'event': 'moved',
          'channel': 'order-1',
          'data': {'lat': 1},
        })
        ..push({'event': 'moved', 'channel': 'order-2', 'data': {}})
        ..server.add('not json');
      time.flushMicrotasks();
      expect(received.single.data, {'lat': 1});

      unawaited(a.cancel());
      time.flushMicrotasks();
      expect(state(), LiveState.on);
      unawaited(b.cancel());
      time.flushMicrotasks();
      expect(connections.single.log.last, 'leave order-1');
      expect(connections.single.isClosed, isTrue);
      expect(state(), LiveState.off);
    });
  });

  test('a provider can listen while it is built and removed', () {
    run((time) {
      final count = StreamProvider.autoDispose(
        (ref) => ref
            .watch(liveProvider.notifier)
            .channel('order-1')
            .map((message) => message.data['count']),
      );
      final subscription = app.container.listen(count, (_, _) {});
      time.flushMicrotasks();
      connections.single.push({
        'event': 'count',
        'channel': 'order-1',
        'data': {'count': 3},
      });
      time.flushMicrotasks();
      expect(app.container.read(count).value, 3);
      subscription.close();
      time.elapse(const Duration(seconds: 1));
      expect(state(), LiveState.off);
    });
  });

  test('comes back after a break and joins its channels again', () {
    run((time) {
      final listener = live().channel('chat').listen((_) {});
      time.flushMicrotasks();
      isBroken = true;
      unawaited(connections.last.server.close());
      time.flushMicrotasks();
      expect(state(), LiveState.off);
      time.elapse(const Duration(seconds: 10));
      expect(connections, hasLength(1));

      isBroken = false;
      time.elapse(const Duration(seconds: 20));
      expect(connections, hasLength(2));
      expect(connections.last.log.first, 'join chat');
      unawaited(listener.cancel());
    });
  });

  test('notices a silent connection', () {
    run((time) {
      final listener = live().messages.listen((_) {});
      time.flushMicrotasks();
      time.elapse(const Duration(seconds: 25));
      expect(connections.last.log, ['ping']);
      connections.last.push({'event': 'pong'});
      time.elapse(const Duration(seconds: 25));
      expect(connections, hasLength(1));
      // No answer this time.
      time.elapse(const Duration(seconds: 15));
      expect(connections, hasLength(2));
      unawaited(listener.cancel());
      time.flushMicrotasks();
    });
  });

  test('messages wait until there is a connection', () {
    run((time) {
      isBroken = true;
      live()
        ..send('typing', channel: 'chat')
        ..send('typing', channel: 'chat');
      time.elapse(const Duration(seconds: 1));
      isBroken = false;
      time.elapse(const Duration(seconds: 10));
      expect(connections.single.log, ['typing chat', 'typing chat']);
    });
  });

  test('sends the token and reconnects for another user', () {
    run((time) {
      final listener = live().messages.listen((_) {});
      time.flushMicrotasks();
      expect(headers.single, isEmpty);
      unawaited(
        app.container
            .read(sessionProvider.notifier)
            .signIn(const AuthTokens(accessToken: 'abc', userId: '1')),
      );
      time.flushMicrotasks();
      expect(connections.first.isClosed, isTrue);
      expect(headers.last, {'Authorization': 'Bearer abc'});
      unawaited(listener.cancel());
      time.flushMicrotasks();
    });
  });

  test('stays off without an address or a connection', () {
    run((time) {
      final other = TestApp();
      unawaited(
        other.container
            .read(liveProvider.notifier)
            .messages
            .listen((_) {})
            .cancel(),
      );
      expect(other.container.read(liveProvider), LiveState.off);

      app.connection.add(false);
      time.flushMicrotasks();
      final listener = live().messages.listen((_) {});
      time.elapse(const Duration(minutes: 1));
      expect(connections, isEmpty);
      app.connection.add(true);
      time.flushMicrotasks();
      expect(state(), LiveState.on);
      unawaited(listener.cancel());
      time.flushMicrotasks();
    });
  });
}
