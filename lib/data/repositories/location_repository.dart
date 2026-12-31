// FixMyStreet — Location Repository
// ponytail: geolocation + ward resolution, no UI imports

import 'package:geolocator/geolocator.dart';
import 'package:fixmycity/data/models/ward_info.dart';
import 'package:fixmycity/data/repositories/local_storage.dart';

class LocationRepository {
  LocationRepository(this._storage);
  final LocalStorage _storage;

  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationError('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationError('Location permission denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationError('Location permission permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Ward? resolveWardByCoords(double latitude, double longitude) {
    final ward = _storage.getWard();
    if (ward == null) return null;
    // Demo: assign to saved ward regardless of coords (real app would use geo-fencing)
    return ward;
  }

  Future<Ward> resolveWard(Position position) async {
    final ward = resolveWardByCoords(position.latitude, position.longitude);
    if (ward != null) return ward;
    return demoWardFallback(position);
  }

  Ward demoWardFallback(Position position) {
    return Ward(
      wardNumber: 12,
      name: 'Kathmandu Ward 12',
      province: 'Bagmati',
      district: 'Kathmandu',
      municipality: 'Kathmandu Metropolitan City',
      municipalityType: MunicipalityType.metropolitan,
      typicalIssues: ['pothole', 'garbage', 'drainage', 'streetlight'],
    );
  }

  Future<void> saveWard(Ward ward) async {
    await _storage.saveWard(ward);
  }

  Ward? getSavedWard() => _storage.getWard();
}

class LocationError implements Exception {
  final String message;
  LocationError(this.message);
  @override
  String toString() => message;
}
