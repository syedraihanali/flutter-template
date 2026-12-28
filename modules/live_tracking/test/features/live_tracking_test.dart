import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/core.dart';
import 'package:template_flutter/core/realtime/socket_connection.dart';
import 'package:template_flutter/features/live_tracking/controller/position_sharing.dart';
import 'package:template_flutter/features/live_tracking/controller/tracking_controller.dart';
import 'package:template_flutter/features/live_tracking/model/tracking.dart';
import 'package:template_flutter/shared/location/location_service.dart';

import '../helpers/fake_server.dart';
import '../helpers/test_app.dart';

final class _Socket implements SocketConnection {
  final StreamController<String> incoming = StreamController();
  final List<String> sent = [];

  @override
  Stream<String> get messages => incoming.stream;

  @override
  void send(String message) => sent.add(message);

  @override
  Future<void> close() async {}
}

final class _Location implements LocationService {
  final StreamController<DevicePosition> positions = StreamController();

  @override
  Future<DevicePosition> current({bool isPrecise = false}) async =>
      const DevicePosition(GeoPoint(52, 13));

  @override
  Stream<DevicePosition> watch({int everyMeters = 10}) => positions.stream;

  @override
  Future<String?> addressOf(GeoPoint point) async => null;

  @override
  Future<GeoPoint?> find(String address) async => null;

  @override
  Future<void> openSettings() async {}
}

void main() {
  test('the time that is left follows the route', () {
    const route = [GeoPoint(0, 0), GeoPoint(0, 0.01), GeoPoint(0.01, 0.01)];
    final tracking = Tracking(
      target: route.last,
      route: route,
      position: TrackedPosition(route.first, at: DateTime(2026)),
    );
    // Around the corner is longer than straight ahead.
    expect(tracking.metersLeft, closeTo(2224, 5));
    expect(tracking.timeLeft, isNotNull);
    expect(tracking.hasArrived, isFalse);
    final there = tracking.movedTo(
      TrackedPosition(route.last, at: DateTime(2026)),
    );
    expect(there.hasArrived, isTrue);
  });

  test('moves with the live messages', () async {
    final socket = _Socket();
    final app = TestApp(
      config: const AppConfig(
        apiUrl: TestApp.url,
        socketUrl: 'wss://live.test',
      ),
      server: FakeServer(
        (_) => (
          200,
          {
            'target': {'lat': 52.5, 'lng': 13.4},
            'position': {'lat': 52, 'lng': 13, 'at': '2026-05-01T10:00:00Z'},
          },
        ),
      ),
      overrides: [
        socketConnectorProvider.overrideWithValue((_, _) async => socket),
        locationServiceProvider.overrideWithValue(_Location()),
      ],
    );
    final provider = trackingProvider('7');
    final subscription = app.container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    await app.container.read(provider.future);
    double latitude() =>
        app.container.read(provider).requireValue.position!.point.latitude;

    socket.incoming
      ..add(
        '{"event":"moved","channel":"tracking-7",'
        '"data":{"lat":52.1,"lng":13,"at":"2026-05-01T10:01:00Z"}}',
      )
      // Too late, the newer one is already there.
      ..add(
        '{"event":"moved","channel":"tracking-7",'
        '"data":{"lat":51,"lng":13,"at":"2026-05-01T09:00:00Z"}}',
      );
    await eventually(() => latitude() != 52);
    await Future<void>.delayed(Duration.zero);
    expect(latitude(), 52.1);

    // The server still answers with the first position.
    await app.container.read(provider.notifier).refresh();
    expect(latitude(), 52.1);

    await app.container.read(positionSharingProvider.notifier).start('7');
    expect(socket.sent.last, contains('"moved"'));
    expect(app.container.read(positionSharingProvider), '7');
  });
}
