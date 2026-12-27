import 'dart:async';
import 'dart:developer';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationProblem {
  /// Location is switched off for the whole phone.
  turnedOff,

  /// The user said no.
  denied,

  /// The user said no and the system does not ask again.
  deniedForever,

  /// No position in time, for example inside a building.
  notFound,
}

typedef LocationResult = ({Position? position, LocationProblem? problem});

/// The location of the phone while the app is open. Setup and store rules:
/// recipes/README.md.
///
/// Call it when the user taps something that needs a location. The user may
/// always say no, so every screen also offers another way, such as typing the
/// address:
///
/// ```dart
/// final (:position, :problem) = await LocationService.getCurrent();
/// if (position == null) {
///   // Show the address field. For turnedOff and deniedForever a small
///   // "Open Settings" button may call LocationService.openSettings(problem!).
///   // Never open it without a tap.
/// }
/// ```
final class LocationService {
  LocationService._();

  /// [precise] needs ACCESS_FINE_LOCATION, which Google Play must approve. The
  /// normal, approximate position is enough for cities, shops and distances.
  static Future<LocationResult> getCurrent({bool precise = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _problem(LocationProblem.turnedOff);
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return _problem(LocationProblem.deniedForever);
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return _problem(LocationProblem.denied);
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: precise ? LocationAccuracy.high : LocationAccuracy.low,
          timeLimit: const Duration(seconds: 15),
        ),
      );
      return (position: position, problem: null);
    } on TimeoutException {
      return _lastKnown();
    } catch (error) {
      log("LocationService: $error");
      return _problem(LocationProblem.notFound);
    }
  }

  static LocationResult _problem(LocationProblem problem) =>
      (position: null, problem: problem);

  /// Better than nothing when there is no new position in time.
  static Future<LocationResult> _lastKnown() async {
    try {
      final Position? last = await Geolocator.getLastKnownPosition();
      if (last != null) return (position: last, problem: null);
    } catch (error) {
      log("LocationService: $error");
    }
    return _problem(LocationProblem.notFound);
  }

  /// Only from a button the user taps. On iOS it opens the page of this app,
  /// the only settings page Apple allows.
  static Future<bool> openSettings(LocationProblem problem) =>
      problem == LocationProblem.turnedOff
          ? Geolocator.openLocationSettings()
          : Geolocator.openAppSettings();

  /// `Main Street 1, Berlin, Germany`, or null when there is no address.
  static Future<String?> addressOf(double latitude, double longitude) async {
    try {
      final List<Placemark> places =
          await Geocoding().placemarkFromCoordinates(latitude, longitude);
      if (places.isEmpty) return null;
      final Placemark place = places.first;
      final String address = [place.street, place.locality, place.country]
          .whereType<String>()
          .where((part) => part.trim().isNotEmpty)
          .join(', ');
      return address.isEmpty ? null : address;
    } catch (error) {
      log("LocationService.addressOf: $error");
      return null;
    }
  }

  /// `850 m` or `2.4 km`.
  static String distance(
      double fromLat, double fromLng, double toLat, double toLng) {
    final double meters =
        Geolocator.distanceBetween(fromLat, fromLng, toLat, toLng);
    if (meters < 999.5) return "${meters.round()} m";
    final double kilometers = meters / 1000;
    return "${kilometers.toStringAsFixed(kilometers < 10 ? 1 : 0)} km";
  }
}
