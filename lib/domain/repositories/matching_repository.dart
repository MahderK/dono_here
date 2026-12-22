import '../models/blood_request.dart';
import '../models/donor_profile.dart';

/// Returns donor suggestions ranked best match first for a blood request.
abstract interface class MatchingRepository {
  Future<List<DonorProfile>> findDonorsFor(BloodRequest request);
}
