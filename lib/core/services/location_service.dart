/// Why a location could not be read. Every value has its own message and
/// recovery action in the UI, so keep them separate.
enum LocationFailure {
  /// The user said "No" to the permission dialog (we may ask again).
  permissionDenied,

  /// "Don't ask again" / blocked in Settings: only Settings can fix it.
  permissionPermanentlyDenied,

  /// The phone's location switch is off.
  serviceDisabled,

  /// No position arrived in time.
  timedOut,

  /// Anything else (platform error, unknown permission state).
  unknown,
}

/// Outcome of asking for the current location: a position or a failure.
/// A sealed class, so the compiler makes every caller handle both cases.
sealed class LocationResult {
  const LocationResult();
}

final class LocationFound extends LocationResult {
  const LocationFound({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

final class LocationUnavailable extends LocationResult {
  const LocationUnavailable(this.failure);

  final LocationFailure failure;
}

/// The device feature behind an interface: widgets and providers never call a
/// plugin directly, and tests use a fake.
abstract interface class LocationService {
  /// Reads the current (approximate) location once. Never throws: every
  /// problem is returned as [LocationUnavailable].
  Future<LocationResult> getCurrentLocation();

  /// Opens this app's page in the system Settings (for blocked permission).
  Future<void> openAppSettings();

  /// Opens the system location switch (for "location services off").
  Future<void> openLocationSettings();
}
