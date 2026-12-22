import '../../domain/models/blood_request.dart';
import '../../domain/models/donor_profile.dart';

/// Wraps locally cached data with the timestamp when it was stored.
class CachedResult<T> {
  const CachedResult({required this.data, required this.cachedAt});

  final T data;
  final DateTime cachedAt;
}

/// Persistence interface used by repositories without depending on Drift APIs.
abstract interface class LocalCacheService {
  Future<void> cacheBloodRequests(
    List<BloodRequest> requests, {
    DateTime? cachedAt,
  });

  Future<void> upsertBloodRequest(BloodRequest request, {DateTime? cachedAt});

  Future<CachedResult<List<BloodRequest>>?> getCachedBloodRequests();

  Future<CachedResult<List<BloodRequest>>?> getCachedOpenRequests();

  Future<CachedResult<List<BloodRequest>>?> getCachedRequestsByRequester(
    String requesterId,
  );

  Future<CachedResult<BloodRequest>?> getCachedBloodRequestById(String id);

  Future<void> cacheDonorProfiles(
    List<DonorProfile> profiles, {
    DateTime? cachedAt,
  });

  Future<void> upsertDonorProfile(DonorProfile profile, {DateTime? cachedAt});

  Future<CachedResult<List<DonorProfile>>?> getCachedDonorProfiles();

  Future<CachedResult<DonorProfile>?> getCachedDonorProfileByUserId(
    String userId,
  );

  Future<void> clearAll();
}
