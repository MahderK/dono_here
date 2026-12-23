import 'dart:math' as math;

/// Raised when a request sent to the matching service is invalid.
class MatchingRequestException implements Exception {
  const MatchingRequestException(this.message);

  final String message;

  @override
  String toString() => 'MatchingRequestException: $message';
}

/// Pure-Dart implementation of the `POST /v1/matching/donors` contract (#28).
///
/// Kept free of Flutter and package dependencies so it can be run directly with
/// `dart run tools/matching_server.dart` and unit-tested in `flutter test`.
class MatchingService {
  MatchingService({List<Map<String, dynamic>> donors = const []})
      : _donors = donors.map(parseDonor).toList(growable: false);

  final List<Map<String, dynamic>> _donors;

  static const Set<String> bloodTypes = {
    'aPositive',
    'aNegative',
    'bPositive',
    'bNegative',
    'abPositive',
    'abNegative',
    'oPositive',
    'oNegative',
  };

  /// Red-cell donor → recipient compatibility (donor can donate to recipient).
  static const Map<String, Set<String>> _donatesTo = {
    'oNegative': {
      'oNegative',
      'oPositive',
      'aNegative',
      'aPositive',
      'bNegative',
      'bPositive',
      'abNegative',
      'abPositive',
    },
    'oPositive': {'oPositive', 'aPositive', 'bPositive', 'abPositive'},
    'aNegative': {'aNegative', 'aPositive', 'abNegative', 'abPositive'},
    'aPositive': {'aPositive', 'abPositive'},
    'bNegative': {'bNegative', 'bPositive', 'abNegative', 'abPositive'},
    'bPositive': {'bPositive', 'abPositive'},
    'abNegative': {'abNegative', 'abPositive'},
    'abPositive': {'abPositive'},
  };

  /// Decodes the donor list from `tools/matching_donors.json`.
  static List<Map<String, dynamic>> parseDonors(Object? decoded) {
    if (decoded is! List) {
      throw const FormatException('Donor data must be a JSON list');
    }
    return decoded.map(parseDonor).toList(growable: false);
  }

  /// Validates and normalizes one donor record to the #28 wire shape.
  static Map<String, dynamic> parseDonor(Object? decoded) {
    final json = _asMap(decoded, 'donor');
    final id = _asString(json['id'], 'id');
    final userId = _asString(json['userId'], 'userId');
    final area = _asString(json['area'], 'area');
    final bloodType = _asString(json['bloodType'], 'bloodType');
    if (!bloodTypes.contains(bloodType)) {
      throw FormatException('Unknown bloodType for donor $id: $bloodType');
    }
    final latitude = _asDouble(json['latitude'], 'latitude');
    final longitude = _asDouble(json['longitude'], 'longitude');
    final isAvailable = json['isAvailable'];
    final isVisible = json['isVisible'];
    if (isAvailable is! bool || isVisible is! bool) {
      throw FormatException('Donor $id needs boolean isAvailable/isVisible');
    }
    final updatedAt = _asString(json['updatedAt'], 'updatedAt');
    if (DateTime.tryParse(updatedAt) == null) {
      throw FormatException('Donor $id has an invalid updatedAt timestamp');
    }
    final lastDonation = json['lastDonation'];
    if (lastDonation != null &&
        (lastDonation is! String || DateTime.tryParse(lastDonation) == null)) {
      throw FormatException('Donor $id has an invalid lastDonation timestamp');
    }

    return {
      'id': id,
      'userId': userId,
      'area': area,
      'bloodType': bloodType,
      'latitude': latitude,
      'longitude': longitude,
      'isAvailable': isAvailable,
      'isVisible': isVisible,
      'updatedAt': updatedAt,
      'lastDonation': lastDonation,
    };
  }

  Map<String, dynamic> health() => {
        'status': 'ok',
        'service': 'dono-here-matching',
        'donors': _donors.length,
      };

  /// Returns `{"matches": [...]}` ordered best match first.
  Map<String, dynamic> matchDonors(Object? payload) {
    final body = _asMap(payload, 'body');
    final request = _asMap(body['request'], 'request');
    final bloodType = _asString(request['bloodTypeNeeded'], 'bloodTypeNeeded');
    if (!bloodTypes.contains(bloodType)) {
      throw MatchingRequestException('Unknown bloodTypeNeeded: $bloodType');
    }

    final area = request['area'] is String ? request['area'] as String : '';
    final latitude = _optionalDouble(request['latitude'], 'latitude');
    final longitude = _optionalDouble(request['longitude'], 'longitude');
    final limit = _optionalLimit(body['limit']);

    final matches = <Map<String, dynamic>>[];
    for (final donor in _donors) {
      if (donor['isAvailable'] != true || donor['isVisible'] != true) continue;

      final compatibility = _compatibility(bloodType, donor['bloodType'] as String);
      if (compatibility == null) continue;

      final sameArea = area.isNotEmpty && donor['area'] == area;
      final distanceKm = latitude != null && longitude != null
          ? _haversineKm(
              latitude,
              longitude,
              donor['latitude'] as double,
              donor['longitude'] as double,
            )
          : null;

      matches.add({
        'donor': Map<String, dynamic>.of(donor),
        'compatibility': compatibility,
        'distanceKm': distanceKm == null
            ? null
            : _roundDouble(distanceKm, 2),
        'sameArea': sameArea,
        'rankScore': _rankScore(
          compatibility: compatibility,
          sameArea: sameArea,
          distanceKm: distanceKm,
        ),
      });
    }

    matches.sort((a, b) {
      final byScore = (b['rankScore'] as double)
          .compareTo(a['rankScore'] as double);
      if (byScore != 0) return byScore;
      final aId = (a['donor'] as Map<String, dynamic>)['id'] as String;
      final bId = (b['donor'] as Map<String, dynamic>)['id'] as String;
      return aId.compareTo(bId);
    });

    return {'matches': matches.take(limit).toList()};
  }

  String? _compatibility(String recipient, String donor) {
    if (recipient == donor) return 'exact';
    return _donatesTo[donor]?.contains(recipient) == true ? 'compatible' : null;
  }

  double _rankScore({
    required String compatibility,
    required bool sameArea,
    required double? distanceKm,
  }) {
    final base = compatibility == 'exact' ? 0.60 : 0.40;
    final areaBonus = sameArea ? 0.15 : 0.0;
    final distanceBonus = distanceKm == null
        ? 0.0
        : math.max(0.0, 0.25 * (1 - distanceKm / 25));
    return _roundDouble(base + areaBonus + distanceBonus, 4);
  }

  static double _roundDouble(double value, int places) =>
      double.parse(value.toStringAsFixed(places));

  double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const radiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return radiusKm * 2 * math.asin(math.sqrt(math.min(1.0, a)));
  }

  double _toRadians(double degrees) => degrees * math.pi / 180;

  static Map<String, dynamic> _asMap(Object? value, String field) {
    if (value is Map<String, dynamic>) return value;
    throw MatchingRequestException('Missing or invalid "$field" object');
  }

  static String _asString(Object? value, String field) {
    if (value is String && value.isNotEmpty) return value;
    throw MatchingRequestException('Missing or invalid "$field"');
  }

  static double _asDouble(Object? value, String field) {
    if (value is num) return value.toDouble();
    throw FormatException('Missing or invalid "$field"');
  }

  static double? _optionalDouble(Object? value, String field) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    throw MatchingRequestException('Invalid "$field"');
  }

  static int _optionalLimit(Object? value) {
    if (value == null) return 20;
    if (value is int && value >= 1 && value <= 100) return value;
    throw const MatchingRequestException(
      'limit must be an integer between 1 and 100',
    );
  }
}
