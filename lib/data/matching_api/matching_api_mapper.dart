import 'package:dono_here/domain/models/enums.dart';

import '../../domain/models/donor_match.dart';
import '../../domain/models/donor_profile.dart';
import 'donor_match_dto.dart';
import 'matching_api_exception.dart';

class MatchingApiMapper {
  const MatchingApiMapper();

  DonorMatch toDomain(DonorMatchDto dto) {
    return DonorMatch(
      profile: toDonorProfile(dto.donor),
      distanceKm: dto.distanceKm,
      sameArea: dto.sameArea,
      compatibility: dto.compatibility,
      rankScore: dto.rankScore,
    );
  }

  DonorProfile toDonorProfile(DonorProfileDto dto) {
    return DonorProfile(
      id: dto.id,
      userId: dto.userId,
      area: dto.area,
      bloodType: _bloodTypeFromWire(dto.bloodType),
      lastDonation: dto.lastDonation,
      latitude: dto.latitude,
      longitude: dto.longitude,
      isAvailable: dto.isAvailable,
      isVisible: dto.isVisible,
      updatedAt: dto.updatedAt,
    );
  }

  BloodType _bloodTypeFromWire(String value) {
    for (final type in BloodType.values) {
      if (type.name == value) return type;
    }
    throw MatchingApiBadResponseException('Unknown blood type: $value');
  }
}
