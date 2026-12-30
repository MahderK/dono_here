import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/geolocator_location_service.dart';
import '../services/location_service.dart';

/// The location service. Tests override it with a fake.
final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);
