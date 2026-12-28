import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../core/services/location_service.dart';

/// [LocationService] backed by the `geolocator` plugin.
///
/// Asks for the lowest accuracy that is enough for "which area am I in", and
/// only when the user taps the button (no background tracking).
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService({
    this.timeout = const Duration(seconds: 12),
  });

  final Duration timeout;

  @override
  Future<LocationResult> getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationUnavailable(LocationFailure.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          return const LocationUnavailable(LocationFailure.permissionDenied);
        case LocationPermission.deniedForever:
          return const LocationUnavailable(
            LocationFailure.permissionPermanentlyDenied,
          );
        case LocationPermission.unableToDetermine:
          return const LocationUnavailable(LocationFailure.unknown);
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          break;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: timeout,
        ),
      );
      return LocationFound(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on TimeoutException {
      return const LocationUnavailable(LocationFailure.timedOut);
    } on LocationServiceDisabledException {
      return const LocationUnavailable(LocationFailure.serviceDisabled);
    } on PermissionDeniedException {
      return const LocationUnavailable(LocationFailure.permissionDenied);
    } catch (_) {
      return const LocationUnavailable(LocationFailure.unknown);
    }
  }

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
