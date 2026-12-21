import 'donor_profile.dart';

class DonorMatch {
  const DonorMatch({
    required this.profile,
    this.distanceKm,
    this.sameArea,
    this.compatibility,
    this.rankScore,
  });

  final DonorProfile profile;
  final double? distanceKm;
  final bool? sameArea;
  final String? compatibility;
  final double? rankScore;
}
