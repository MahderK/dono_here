import 'matching_api_exception.dart';

class MatchingDonorsResponseDto {
  const MatchingDonorsResponseDto({required this.matches});

  final List<DonorMatchDto> matches;

  factory MatchingDonorsResponseDto.fromJson(Map<String, dynamic> json) {
    final matchesJson = json['matches'];
    if (matchesJson is! List) {
      throw const MatchingApiBadResponseException(
        'Missing or invalid "matches" list',
      );
    }

    return MatchingDonorsResponseDto(
      matches: matchesJson.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const MatchingApiBadResponseException('Invalid match entry');
        }
        return DonorMatchDto.fromJson(item);
      }).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'matches': matches.map((match) => match.toJson()).toList(),
  };
}

class DonorMatchDto {
  const DonorMatchDto({
    required this.donor,
    this.distanceKm,
    this.sameArea,
    this.compatibility,
    this.rankScore,
  });

  final DonorProfileDto donor;
  final double? distanceKm;
  final bool? sameArea;
  final String? compatibility;
  final double? rankScore;

  factory DonorMatchDto.fromJson(Map<String, dynamic> json) {
    final donorJson = json['donor'];
    if (donorJson is! Map<String, dynamic>) {
      throw const MatchingApiBadResponseException(
        'Missing or invalid "donor" object',
      );
    }

    return DonorMatchDto(
      donor: DonorProfileDto.fromJson(donorJson),
      distanceKm: _optionalDouble(json['distanceKm'], 'distanceKm'),
      sameArea: _optionalBool(json['sameArea'], 'sameArea'),
      compatibility: _optionalString(json['compatibility'], 'compatibility'),
      rankScore: _optionalDouble(json['rankScore'], 'rankScore'),
    );
  }

  Map<String, dynamic> toJson() => {
    'donor': donor.toJson(),
    'distanceKm': distanceKm,
    'sameArea': sameArea,
    'compatibility': compatibility,
    'rankScore': rankScore,
  };
}

class DonorProfileDto {
  const DonorProfileDto({
    required this.id,
    required this.userId,
    required this.area,
    required this.bloodType,
    required this.latitude,
    required this.longitude,
    required this.isAvailable,
    required this.isVisible,
    required this.updatedAt,
    this.lastDonation,
  });

  final String id;
  final String userId;
  final String area;
  final String bloodType;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final bool isVisible;
  final DateTime updatedAt;
  final DateTime? lastDonation;

  factory DonorProfileDto.fromJson(Map<String, dynamic> json) {
    return DonorProfileDto(
      id: _requiredString(json['id'], 'id'),
      userId: _requiredString(json['userId'], 'userId'),
      area: _requiredString(json['area'], 'area'),
      bloodType: _requiredString(json['bloodType'], 'bloodType'),
      latitude: _requiredDouble(json['latitude'], 'latitude'),
      longitude: _requiredDouble(json['longitude'], 'longitude'),
      isAvailable: _requiredBool(json['isAvailable'], 'isAvailable'),
      isVisible: _requiredBool(json['isVisible'], 'isVisible'),
      updatedAt: _requiredDateTime(json['updatedAt'], 'updatedAt'),
      lastDonation: _optionalDateTime(json['lastDonation'], 'lastDonation'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'area': area,
    'bloodType': bloodType,
    'latitude': latitude,
    'longitude': longitude,
    'isAvailable': isAvailable,
    'isVisible': isVisible,
    'updatedAt': updatedAt.toIso8601String(),
    'lastDonation': lastDonation?.toIso8601String(),
  };
}

String _requiredString(Object? value, String field) {
  if (value is String && value.isNotEmpty) return value;
  throw MatchingApiBadResponseException('Missing or invalid "$field"');
}

String? _optionalString(Object? value, String field) {
  if (value == null) return null;
  if (value is String) return value;
  throw MatchingApiBadResponseException('Invalid "$field"');
}

double _requiredDouble(Object? value, String field) {
  if (value is num) return value.toDouble();
  throw MatchingApiBadResponseException('Missing or invalid "$field"');
}

double? _optionalDouble(Object? value, String field) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  throw MatchingApiBadResponseException('Invalid "$field"');
}

bool _requiredBool(Object? value, String field) {
  if (value is bool) return value;
  throw MatchingApiBadResponseException('Missing or invalid "$field"');
}

bool? _optionalBool(Object? value, String field) {
  if (value == null) return null;
  if (value is bool) return value;
  throw MatchingApiBadResponseException('Invalid "$field"');
}

DateTime _requiredDateTime(Object? value, String field) {
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw MatchingApiBadResponseException('Missing or invalid "$field"');
}

DateTime? _optionalDateTime(Object? value, String field) {
  if (value == null) return null;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw MatchingApiBadResponseException('Invalid "$field"');
}
