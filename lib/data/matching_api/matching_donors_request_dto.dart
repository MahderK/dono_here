import '../../domain/models/blood_request.dart';

/// Body for `POST /v1/matching/donors` (see issue #28 for the contract).
class MatchingDonorsRequestDto {
  const MatchingDonorsRequestDto({
    required this.request,
    this.limit = 20,
  });

  factory MatchingDonorsRequestDto.fromBloodRequest(
    BloodRequest request, {
    int limit = 20,
  }) => MatchingDonorsRequestDto(request: request, limit: limit);

  final BloodRequest request;
  final int limit;

  Map<String, dynamic> toJson() => {
    'request': {
      'id': request.id,
      'requesterId': request.requesterId,
      'bloodTypeNeeded': request.bloodTypeNeeded.name,
      'unitsNeeded': request.unitsNeeded,
      'hospital': request.hospital,
      'area': request.area,
      'latitude': request.latitude,
      'longitude': request.longitude,
      'urgency': request.urgency.name,
      'status': request.status.name,
      'createdAt': request.createdAt.toIso8601String(),
    },
    'limit': limit,
  };
}
