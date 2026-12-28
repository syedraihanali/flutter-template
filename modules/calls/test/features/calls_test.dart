import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/core.dart';
import 'package:template_flutter/core/realtime/socket_connection.dart';
import 'package:template_flutter/features/calls/controller/call_controller.dart';
import 'package:template_flutter/features/calls/data/call_media.dart';
import 'package:template_flutter/features/calls/model/call.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

final class _Socket implements SocketConnection {
  final StreamController<String> incoming = StreamController();
  final List<Json> sent = [];

  void receive(String event, Json data) => incoming.add(
    jsonEncode({'event': event, 'channel': 'user-me', 'data': data}),
  );

  List<Json> named(String event) =>
      sent.where((message) => message['event'] == event).toList();

  @override
  Stream<String> get messages => incoming.stream;

  @override
  void send(String message) => sent.add(jsonDecode(message) as Json);

  @override
  Future<void> close() async {}
}

final class _Media implements CallMedia {
  final StreamController<MediaConnection> states = StreamController();
  final List<String> log = [];
  bool isClosed = false;

  @override
  Future<void> open({
    required bool hasVideo,
    required List<Json> servers,
  }) async => log.add('open');

  @override
  Future<String> createOffer() async => 'my offer';

  @override
  Future<String> createAnswer(String offer) async => 'answer to $offer';

  @override
  Future<void> receiveAnswer(String answer) async => log.add(answer);

  @override
  Stream<Json> get candidates => const Stream.empty();

  @override
  Future<void> addCandidate(Json candidate) async =>
      log.add(candidate.getString('candidate'));

  @override
  Stream<MediaConnection> get connection => states.stream;

  @override
  void setMuted({required bool isMuted}) => log.add('muted $isMuted');

  @override
  void setCameraOn({required bool isOn}) {}

  @override
  Future<void> switchCamera() async {}

  @override
  Future<void> setSpeakerOn({required bool isOn}) async {}

  @override
  Widget buildOwnVideo() => const SizedBox();

  @override
  Widget buildOtherVideo() => const SizedBox();

  @override
  Future<void> close() async => isClosed = true;
}

void main() {
  late _Socket socket;
  late _Media media;
  const ada = CallPeer(id: 'ada', name: 'Ada');

  Future<TestApp> connected() async {
    socket = _Socket();
    media = _Media();
    final app = startedApp(
      server: FakeServer(),
      config: const AppConfig(
        apiUrl: TestApp.url,
        socketUrl: 'wss://live.test',
      ),
      overrides: [
        socketConnectorProvider.overrideWithValue((_, _) async => socket),
        callMediaProvider.overrideWithValue(() => media),
      ],
    );
    await app.container
        .read(sessionProvider.notifier)
        .signIn(const AuthTokens(accessToken: 'token', userId: 'me'));
    return app;
  }

  Json invite(String id) => {
    'call': id,
    'offer': 'their offer',
    'video': false,
    'from': {'id': 'ada', 'name': 'Ada'},
  };

  test('calls somebody and talks', () async {
    final app = await connected();
    final subscription = app.container.listen(callProvider, (_, _) {});
    addTearDown(subscription.close);
    Call? call() => app.container.read(callProvider);

    await app.container.read(callProvider.notifier).start(ada);
    await eventually(() => socket.named('call.invite').isNotEmpty);
    expect(socket.named('call.invite').single['channel'], 'user-ada');
    expect(call()!.phase, CallPhase.calling);

    socket.receive('call.answer', {'call': call()!.id, 'answer': 'yes'});
    await eventually(() => media.log.contains('yes'));
    media.states.add(MediaConnection.connected);
    await eventually(() => call()!.phase == CallPhase.talking);

    app.container.read(callProvider.notifier).hangUp();
    expect(call()!.phase, CallPhase.ended);
    expect(media.isClosed, isTrue);
    expect(
      socket.named('call.end').single['data'],
      containsPair('reason', 'hungUp'),
    );
  });

  test('a second caller hears that the line is busy', () async {
    final app = await connected();
    final subscription = app.container.listen(callProvider, (_, _) {});
    addTearDown(subscription.close);
    await eventually(() => socket.named('join').isNotEmpty);
    socket.receive('call.invite', invite('1'));
    await eventually(() => app.container.read(callProvider) != null);
    socket.receive('call.invite', invite('2'));
    await eventually(() => socket.named('call.end').isNotEmpty);
    expect(app.container.read(callProvider)!.id, '1');
    expect(
      socket.named('call.end').single['data'],
      allOf(containsPair('call', '2'), containsPair('reason', 'busy')),
    );
  });

  testWidgets('an incoming call opens its page', (tester) async {
    tester.useScreen(phone);
    final app = (await tester.runAsync(connected))!;
    await app.open(tester);
    await tester.wait();
    socket
      ..receive('call.invite', invite('1'))
      // Often faster than the user.
      ..receive('call.candidate', {'call': '1', 'candidate': 'way 1'});
    await tester.wait();
    expect(find.text('is calling you'), findsOneWidget);

    expect(find.byTooltip('Accept'), findsOneWidget);
    // Not with a tap, because a request needs real time.
    await tester.runAsync(app.container.read(callProvider.notifier).accept);
    await tester.wait();
    expect(socket.named('call.answer'), hasLength(1));
    expect(media.log, contains('way 1'));
    media.states.add(MediaConnection.connected);
    await tester.wait();
    await tester.tap(find.byTooltip('Microphone off'));
    expect(media.log, contains('muted true'));

    socket.receive('call.end', {'call': '1', 'reason': 'hungUp'});
    await tester.wait();
    await tester.wait();
    expect(find.text('Ada'), findsNothing);
    await tester.closeApp();
  });
}
