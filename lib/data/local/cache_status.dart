/// Represents whether repository reads are currently serving live or cached data.
class CacheStatus {
  const CacheStatus({required this.isOffline, this.lastCachedAt});

  const CacheStatus.live({this.lastCachedAt}) : isOffline = false;

  const CacheStatus.offline({required this.lastCachedAt}) : isOffline = true;

  final bool isOffline;
  final DateTime? lastCachedAt;
}
