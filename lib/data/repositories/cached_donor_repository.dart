import '../../domain/models/donor_profile.dart';
import '../../domain/repositories/donor_repository.dart';
import '../local/cache_status.dart';
import '../local/local_cache_service.dart';

/// Decorates any [DonorRepository] with local read-through caching.
///
/// Successful remote reads populate [LocalCacheService]. When a remote read
/// fails, cached data is returned (with [CacheStatus.offline]) if available;
/// if no cache exists, the original error is rethrown.
class CachedDonorRepository implements DonorRepository {
  CachedDonorRepository({
    required this._remote,
    required this._cache,
    this._onStatusChanged,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DonorRepository _remote;
  final LocalCacheService _cache;
  final void Function(CacheStatus status)? _onStatusChanged;
  final DateTime Function() _clock;

  @override
  Future<List<DonorProfile>> getAvailableDonors() async {
    try {
      final remoteItems = await _remote.getAvailableDonors();
      final cachedAt = _clock().toUtc();
      await _cache.cacheDonorProfiles(remoteItems, cachedAt: cachedAt);
      _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
      return remoteItems;
    } catch (_) {
      final cached = await _cache.getCachedDonorProfiles();
      if (cached != null) {
        _onStatusChanged?.call(
          CacheStatus.offline(lastCachedAt: cached.cachedAt),
        );
        return cached.data.where((d) => d.isAvailable && d.isVisible).toList();
      }
      rethrow;
    }
  }

  @override
  Future<DonorProfile?> getByUserId(String userId) async {
    try {
      final remoteItem = await _remote.getByUserId(userId);
      if (remoteItem != null) {
        final cachedAt = _clock().toUtc();
        await _cache.upsertDonorProfile(remoteItem, cachedAt: cachedAt);
        _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
      } else {
        // A successful "no profile" read means we're online; clear stale offline state.
        _onStatusChanged?.call(const CacheStatus.live());
      }
      return remoteItem;
    } catch (_) {
      final cached = await _cache.getCachedDonorProfileByUserId(userId);
      if (cached != null) {
        _onStatusChanged?.call(
          CacheStatus.offline(lastCachedAt: cached.cachedAt),
        );
        return cached.data;
      }
      rethrow;
    }
  }

  @override
  Future<DonorProfile?> getDonorProfile(String id) async {
    try {
      final remoteItem = await _remote.getDonorProfile(id);
      if (remoteItem != null) {
        final cachedAt = _clock().toUtc();
        await _cache.upsertDonorProfile(remoteItem, cachedAt: cachedAt);
        _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
      } else {
        // A successful "not found" means we're online; clear stale offline state.
        _onStatusChanged?.call(const CacheStatus.live());
      }
      return remoteItem;
    } catch (_) {
      final cached = await _cache.getCachedDonorProfiles();
      if (cached != null) {
        for (final donor in cached.data) {
          if (donor.id == id) {
            _onStatusChanged?.call(
              CacheStatus.offline(lastCachedAt: cached.cachedAt),
            );
            return donor;
          }
        }
      }
      rethrow;
    }
  }

  @override
  Future<DonorProfile> saveDonorProfile(DonorProfile profile) async {
    final saved = await _remote.saveDonorProfile(profile);
    final cachedAt = _clock().toUtc();
    await _cache.upsertDonorProfile(saved, cachedAt: cachedAt);
    _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
    return saved;
  }
}
