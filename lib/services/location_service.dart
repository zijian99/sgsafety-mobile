import 'package:geolocator/geolocator.dart';

class GpsLocationResult {
  final double lat;
  final double lng;

  const GpsLocationResult({required this.lat, required this.lng});
}

class LocationService {
  Future<({GpsLocationResult? position, String? error})> getCurrentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return (
          position: null,
          error: 'Location services are disabled. Use 6-digit postal search instead.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return (
          position: null,
          error: 'Location permission denied. You can still search by 6-digit Singapore postal code.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 7),
        ),
      );
      return (
        position: GpsLocationResult(lat: pos.latitude, lng: pos.longitude),
        error: null,
      );
    } catch (_) {
      return (
        position: null,
        error: 'GPS unavailable right now. Showing Singapore postal reference instead.',
      );
    }
  }
}
