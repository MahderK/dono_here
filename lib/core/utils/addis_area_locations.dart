import 'addis_areas.dart';
import 'geo.dart';

/// Approximate centre of each area in [kAddisAreas]. Used to turn a GPS
/// position into the nearest area name, and to give a manually chosen area a
/// sensible location. Keep the keys in sync with [kAddisAreas].
const Map<String, ({double latitude, double longitude})> kAddisAreaCenters = {
  'Arat Kilo': (latitude: 9.0344, longitude: 38.7607),
  'Bole': (latitude: 8.9961, longitude: 38.7860),
  'CMC': (latitude: 9.0210, longitude: 38.8190),
  'Gerji': (latitude: 9.0090, longitude: 38.8250),
  'Kazanchis': (latitude: 9.0190, longitude: 38.7690),
  'Kirkos': (latitude: 9.0010, longitude: 38.7580),
  'Lideta': (latitude: 9.0120, longitude: 38.7340),
  'Megenagna': (latitude: 9.0200, longitude: 38.7990),
  'Merkato': (latitude: 9.0330, longitude: 38.7350),
  'Mexico': (latitude: 9.0100, longitude: 38.7440),
  'Piassa': (latitude: 9.0360, longitude: 38.7510),
  'Sarbet': (latitude: 8.9920, longitude: 38.7390),
};

/// The centre of [area], or null for an area we have no centre for.
({double latitude, double longitude})? addisAreaCenter(String area) =>
    kAddisAreaCenters[area];

/// The area whose centre is closest to the position, or null when the
/// position is farther than [maxDistanceKm] from every area (the user is not
/// in Addis Ababa).
String? nearestAddisArea(
  double latitude,
  double longitude, {
  double maxDistanceKm = 20,
}) {
  String? nearest;
  var nearestDistance = double.infinity;
  for (final entry in kAddisAreaCenters.entries) {
    final distance = haversineKm(
      fromLatitude: latitude,
      fromLongitude: longitude,
      toLatitude: entry.value.latitude,
      toLongitude: entry.value.longitude,
    );
    if (distance < nearestDistance) {
      nearest = entry.key;
      nearestDistance = distance;
    }
  }
  return nearestDistance <= maxDistanceKm ? nearest : null;
}
