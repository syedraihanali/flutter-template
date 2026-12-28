import '../../../core/core.dart';

/// Where something was at a moment.
@immutable
final class TrackedPosition {
  const TrackedPosition(this.point, {required this.at, this.heading});

  factory TrackedPosition.fromJson(Json json) => TrackedPosition(
    GeoPoint(json.getDouble('lat'), json.getDouble('lng')),
    heading: json.getDoubleOrNull('heading'),
    at: json.getDate('at', or: clock.now()),
  );

  final GeoPoint point;

  /// The direction of travel in degrees, or null when standing still.
  final double? heading;
  final DateTime at;

  Json toJson() => {
    'lat': point.latitude,
    'lng': point.longitude,
    'heading': ?heading,
    'at': at.toUtc().toIso8601String(),
  };
}

@immutable
final class Tracking {
  const Tracking({required this.target, this.route = const [], this.position});

  factory Tracking.fromJson(Json json) => Tracking(
    target: GeoPoint(
      json.getDouble('target.lat'),
      json.getDouble('target.lng'),
    ),
    route: switch (json.getStringOrNull('route')) {
      final route? => decodePolyline(route),
      null => const [],
    },
    position: json.getObjectOrNull('position', TrackedPosition.fromJson),
  );

  final GeoPoint target;

  /// The whole way, to draw it.
  final List<GeoPoint> route;

  /// Null until the first one arrives.
  final TrackedPosition? position;

  static const double _here = 40;

  /// The meters that are left, along the route where there is one.
  double? get metersLeft {
    final from = position?.point;
    if (from == null) return null;
    if (route.length < 2) return from.distanceTo(target);
    var next = 0;
    for (var i = 1; i < route.length; i++) {
      if (from.distanceTo(route[i]) < from.distanceTo(route[next])) next = i;
    }
    final rest = route.sublist(next);
    return from.distanceTo(rest.first) + rest.meters;
  }

  bool get hasArrived => switch (metersLeft) {
    final meters? => meters <= _here,
    null => false,
  };

  /// An estimate. Use the one of the server where it knows the traffic.
  Duration? get timeLeft => switch (metersLeft) {
    final meters? => travelTime(meters),
    null => null,
  };

  Tracking movedTo(TrackedPosition position) =>
      Tracking(target: target, route: route, position: position);
}
