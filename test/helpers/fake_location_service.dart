import 'dart:async';

import 'package:dono_here/core/services/location_service.dart';

/// A [LocationService] the test controls: no plugin, no permission dialog.
class FakeLocationService implements LocationService {
  FakeLocationService(this.result);

  /// What the next [getCurrentLocation] returns.
  LocationResult result;

  /// When set, [getCurrentLocation] waits for it (to test the "locating" state).
  Completer<LocationResult>? hold;

  int getCount = 0;
  int openAppSettingsCount = 0;
  int openLocationSettingsCount = 0;

  @override
  Future<LocationResult> getCurrentLocation() {
    getCount++;
    final pending = hold;
    if (pending != null) return pending.future;
    return Future.value(result);
  }

  @override
  Future<void> openAppSettings() async {
    openAppSettingsCount++;
  }

  @override
  Future<void> openLocationSettings() async {
    openLocationSettingsCount++;
  }
}
