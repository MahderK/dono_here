import 'dart:math' as math;

/// Straight-line distance in kilometres between two coordinates.
double haversineKm({
  required double fromLatitude,
  required double fromLongitude,
  required double toLatitude,
  required double toLongitude,
}) {
  const earthRadiusKm = 6371.0;
  final dLat = _radians(toLatitude - fromLatitude);
  final dLon = _radians(toLongitude - fromLongitude);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_radians(fromLatitude)) *
          math.cos(_radians(toLatitude)) *
          math.pow(math.sin(dLon / 2), 2);
  return earthRadiusKm * 2 * math.asin(math.sqrt(a));
}

double _radians(double degrees) => degrees * math.pi / 180;

/// Rounds a coordinate to 2 decimal places (about 1 km). Everything we read
/// from the phone's GPS is coarsened with this before it is kept or saved.
double coarsenCoordinate(double value) => (value * 100).round() / 100;
