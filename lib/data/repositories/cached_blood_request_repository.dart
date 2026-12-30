import '../../domain/models/blood_request.dart';
import '../../domain/repositories/blood_request_repository.dart';
import '../local/cache_status.dart';
import '../local/local_cache_service.dart';

/// Decorates any [BloodRequestRepository] with local read-through caching.
///
/// Successful remote reads populate [LocalCacheService]. When a remote read
/// fails, cached data is returned (with [CacheStatus.offline]) if available;
/// if no cache exists, the original error is rethrown so errors are never hidden.
class CachedBloodRequestRepository implements BloodRequestRepository {
  CachedBloodRequestRepository({
    required this._remote,
    required this._cache,
    this._onStatusChanged,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final BloodRequestRepository _remote;
  final LocalCacheService _cache;
  final void Function(CacheStatus status)? _onStatusChanged;
  final DateTime Function() _clock;

  @override
  Future<List<BloodRequest>> getOpenRequests() async {
    try {
      final remoteItems = await _remote.getOpenRequests();
      final cachedAt = _clock().toUtc();
      await _cache.cacheBloodRequests(remoteItems, cachedAt: cachedAt);
      _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
      return remoteItems;
    } catch (_) {
      final cached = await _cache.getCachedOpenRequests();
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
  Future<List<BloodRequest>> getRequestsByRequester(String requesterId) async {
    try {
      final remoteItems = await _remote.getRequestsByRequester(requesterId);
      final cachedAt = _clock().toUtc();
      await _cache.cacheBloodRequests(remoteItems, cachedAt: cachedAt);
      _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
      return remoteItems;
    } catch (_) {
      final cached = await _cache.getCachedRequestsByRequester(requesterId);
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
  Future<BloodRequest?> getRequest(String id) async {
    try {
      final remoteItem = await _remote.getRequest(id);
      if (remoteItem != null) {
        final cachedAt = _clock().toUtc();
        await _cache.upsertBloodRequest(remoteItem, cachedAt: cachedAt);
        _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
      } else {
        // A successful "not found" means we're online; clear stale offline state.
        _onStatusChanged?.call(const CacheStatus.live());
      }
      return remoteItem;
    } catch (_) {
      final cached = await _cache.getCachedBloodRequestById(id);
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
  Future<BloodRequest> saveRequest(BloodRequest request) async {
    final saved = await _remote.saveRequest(request);
    final cachedAt = _clock().toUtc();
    await _cache.upsertBloodRequest(saved, cachedAt: cachedAt);
    _onStatusChanged?.call(CacheStatus.live(lastCachedAt: cachedAt));
    return saved;
  }
}
