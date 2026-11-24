import 'package:geolocator/geolocator.dart';

class LocationService {
  static const double upnLat = -7.75982;
  static const double upnLng = 110.40915;

  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  static Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  static Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      if (permission == LocationPermission.deniedForever) return null;

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 2),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  static double calculateDistanceMeters({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  static bool isWithinRadius({
    required double userLat,
    required double userLng,
    required double spotLat,
    required double spotLng,
    double radiusMeters = 150.0,
  }) {
    final distance = calculateDistanceMeters(
      startLatitude: userLat,
      startLongitude: userLng,
      endLatitude: spotLat,
      endLongitude: spotLng,
    );
    return distance <= radiusMeters;
  }

  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()}m';
    } else {
      final km = meters / 1000;
      return '${km.toStringAsFixed(1)} km';
    }
  }

  static String resolveZoneName(double lat, double lng) {
    const zones = {
      'Condongcatur': (-7.75982, 110.40915),
      'Seturan & Babarsari': (-7.77800, 110.41300),
      'Kota Jogja': (-7.78280, 110.37050),
      'Kaliurang': (-7.69000, 110.41500),
      'Bantul': (-7.83500, 110.34500),
    };
    String nearest = 'Condongcatur';
    double minDistance = double.infinity;
    for (final entry in zones.entries) {
      final dist = calculateDistanceMeters(
        startLatitude: lat,
        startLongitude: lng,
        endLatitude: entry.value.$1,
        endLongitude: entry.value.$2,
      );
      if (dist < minDistance) {
        minDistance = dist;
        nearest = entry.key;
      }
    }
    return nearest;
  }
}
