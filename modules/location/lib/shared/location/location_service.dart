import 'dart:async';

import 'package:geocoding/geocoding.dart' as places;
import 'package:geolocator/geolocator.dart';

import '../../core/core.dart';

/// A position and what is known about it.
@immutable
final class DevicePosition {
  const DevicePosition(this.point, {this.heading, this.accuracy = 0});

  final GeoPoint point;

  /// The direction of travel in degrees, or null when standing still.
  final double? heading;

  /// How many meters it may be wrong.
  final double accuracy;
}

/// Where the user is, while the app is open.
///
/// Call it when the user taps something that needs a position, never at the
/// start. Every method throws a [Failure]: `permission` when the user said no
/// or switched the location off, `timeout` when there is no signal. A page then
/// needs another way, such as typing the address.
abstract interface class LocationService {
  Future<DevicePosition> current({bool isPrecise = false});

  /// A new position after every [everyMeters].
  Stream<DevicePosition> watch({int everyMeters = 10});

  /// `Main Street 1, Berlin, Germany`, or null when there is no address.
  Future<String?> addressOf(GeoPoint point);

  /// The place with this [address], or null.
  Future<GeoPoint?> find(String address);

  /// Opens the settings of the phone. Only after a tap on a button that says
  /// so, the stores do not allow more.
  Future<void> openSettings();
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => const DeviceLocationService(),
);

final class DeviceLocationService implements LocationService {
  const DeviceLocationService();

  @override
  Future<DevicePosition> current({bool isPrecise = false}) async {
    await _askPermission();
    try {
      return _of(
        await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: isPrecise ? LocationAccuracy.high : LocationAccuracy.low,
            timeLimit: const Duration(seconds: 15),
          ),
        ),
      );
    } on TimeoutException {
      // Better than nothing, for example inside of a building.
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) rethrow;
      return _of(last);
    }
  }

  @override
  Stream<DevicePosition> watch({int everyMeters = 10}) async* {
    await _askPermission();
    yield* Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: everyMeters,
      ),
    ).map(_of);
  }

  @override
  Future<String?> addressOf(GeoPoint point) async {
    try {
      final found = await places.Geocoding().placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      final place = found.firstOrNull;
      return [
        place?.street,
        place?.locality,
        place?.country,
      ].nonNulls.where((part) => part.trim().isNotEmpty).join(', ').orNull;
    } catch (error) {
      Log.w('No address', tag: 'location', error: error);
      return null;
    }
  }

  @override
  Future<GeoPoint?> find(String address) async {
    try {
      final found = await places.Geocoding().locationFromAddress(address);
      final place = found.firstOrNull;
      return place == null ? null : GeoPoint(place.latitude, place.longitude);
    } catch (error) {
      Log.w('Address not found', tag: 'location', error: error);
      return null;
    }
  }

  @override
  Future<void> openSettings() async {
    final isOn = await Geolocator.isLocationServiceEnabled();
    await (isOn
        ? Geolocator.openAppSettings()
        : Geolocator.openLocationSettings());
  }

  static Future<void> _askPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const Failure(FailureType.permission, cause: 'switched off');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw Failure(FailureType.permission, cause: permission.name);
    }
  }

  static DevicePosition _of(Position position) => DevicePosition(
    GeoPoint(position.latitude, position.longitude),
    // Below walking speed the direction is only noise.
    heading: position.speed < 0.8 ? null : position.heading,
    accuracy: position.accuracy,
  );
}
