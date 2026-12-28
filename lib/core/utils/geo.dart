import 'dart:math';

import 'package:flutter/foundation.dart';

/// A place on the map. Needs no map package, so repositories and tests can use
/// it. Everything here works without internet.
@immutable
final class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static const double _earthRadius = 6371008.8;

  /// Meters to [other] in a straight line.
  double distanceTo(GeoPoint other) {
    final dLat = _rad(other.latitude - latitude);
    final dLng = _rad(other.longitude - longitude);
    final a =
        pow(sin(dLat / 2), 2) +
        cos(_rad(latitude)) * cos(_rad(other.latitude)) * pow(sin(dLng / 2), 2);
    return 2 * _earthRadius * asin(min(1, sqrt(a)));
  }

  /// The direction to [other] in degrees: 0 is north, 90 is east. Turns the car
  /// on the map.
  double bearingTo(GeoPoint other) {
    final dLng = _rad(other.longitude - longitude);
    final lat1 = _rad(latitude);
    final lat2 = _rad(other.latitude);
    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);
    return (atan2(y, x) * 180 / pi + 360) % 360;
  }

  /// The point on the way to [other]. [t] goes from 0 to 1. Lets a marker glide
  /// between two positions instead of jumping.
  GeoPoint lerp(GeoPoint other, double t) => GeoPoint(
    latitude + (other.latitude - latitude) * t,
    longitude + (other.longitude - longitude) * t,
  );

  /// Whether this point is at most [meters] away from [center].
  bool isWithin(double meters, GeoPoint center) => distanceTo(center) <= meters;

  /// Whether this point lies in the area with these [corners], such as a
  /// delivery zone.
  bool isInside(List<GeoPoint> corners) {
    var isInside = false;
    for (var i = 0, j = corners.length - 1; i < corners.length; j = i++) {
      final a = corners[i];
      final b = corners[j];
      final crosses =
          (a.latitude > latitude) != (b.latitude > latitude) &&
          longitude <
              (b.longitude - a.longitude) *
                      (latitude - a.latitude) /
                      (b.latitude - a.latitude) +
                  a.longitude;
      if (crosses) isInside = !isInside;
    }
    return isInside;
  }

  static double _rad(double degrees) => degrees * pi / 180;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}

extension GeoPath on List<GeoPoint> {
  /// The length of the way in meters.
  double get meters {
    var sum = 0.0;
    for (var i = 1; i < length; i++) {
      sum += this[i - 1].distanceTo(this[i]);
    }
    return sum;
  }

  /// The south-west and north-east corner around all points, to fit a map.
  ({GeoPoint southWest, GeoPoint northEast})? get bounds => isEmpty
      ? null
      : (
          southWest: GeoPoint(
            map((point) => point.latitude).reduce(min),
            map((point) => point.longitude).reduce(min),
          ),
          northEast: GeoPoint(
            map((point) => point.latitude).reduce(max),
            map((point) => point.longitude).reduce(max),
          ),
        );
}

/// How long the rest of the way takes. A person walks 1.4, a bicycle in a city
/// rides 4.5 and a car drives 8 meters per second.
Duration travelTime(double meters, {double metersPerSecond = 8}) =>
    Duration(seconds: (meters / metersPerSecond).round());

/// Reads a route as map services send it ("encoded polyline").
List<GeoPoint> decodePolyline(String text, {int precision = 5}) {
  final factor = pow(10, precision);
  final points = <GeoPoint>[];
  var index = 0;
  var latitude = 0;
  var longitude = 0;

  int next() {
    var shift = 0;
    var result = 0;
    int byte;
    do {
      byte = text.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20 && index < text.length);
    return result.isOdd ? ~(result >> 1) : result >> 1;
  }

  while (index < text.length) {
    latitude += next();
    if (index >= text.length) break;
    longitude += next();
    points.add(GeoPoint(latitude / factor, longitude / factor));
  }
  return points;
}

/// Writes a route in the short form that [decodePolyline] reads.
String encodePolyline(List<GeoPoint> points, {int precision = 5}) {
  final factor = pow(10, precision);
  final text = StringBuffer();
  var latitude = 0;
  var longitude = 0;

  void write(int difference) {
    var value = difference < 0 ? ~(difference << 1) : difference << 1;
    while (value >= 0x20) {
      text.writeCharCode((0x20 | (value & 0x1f)) + 63);
      value >>= 5;
    }
    text.writeCharCode(value + 63);
  }

  for (final point in points) {
    final lat = (point.latitude * factor).round();
    final lng = (point.longitude * factor).round();
    write(lat - latitude);
    write(lng - longitude);
    latitude = lat;
    longitude = lng;
  }
  return text.toString();
}
