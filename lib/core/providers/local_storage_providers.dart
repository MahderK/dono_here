import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/app_database.dart';
import '../../data/local/cache_status.dart';
import '../../data/local/drift_local_cache_service.dart';
import '../../data/local/local_cache_service.dart';
import '../../data/local/preferences_service.dart';

/// Must be overridden at app startup in `main()` (and in tests that use prefs).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden before use.',
  ),
);

/// Wrapper around `SharedPreferences` for simple flags and settings.
final preferencesServiceProvider = Provider<PreferencesService>(
  (ref) => SharedPreferencesService(ref.watch(sharedPreferencesProvider)),
);

/// Single Drift database instance initialized once and closed on dispose.
///
/// Override with `AppDatabase.inMemory()` in tests.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Repository-facing local cache service hiding Drift APIs.
final localCacheServiceProvider = Provider<LocalCacheService>(
  (ref) => DriftLocalCacheService(ref.watch(appDatabaseProvider)),
);

/// Optional cache service used by repository decorators.
///
/// Overridden in `main()` (and in cache tests). Remains `null` in plain unit
/// tests that do not initialize a database plugin.
final activeLocalCacheProvider = Provider<LocalCacheService?>((ref) => null);

class CacheStatusNotifier extends Notifier<CacheStatus> {
  @override
  CacheStatus build() => const CacheStatus.live();

  void update(CacheStatus status) {
    state = status;
  }
}

/// Tracks whether blood request reads are currently serving offline cached data.
final bloodRequestCacheStatusProvider =
    NotifierProvider<CacheStatusNotifier, CacheStatus>(CacheStatusNotifier.new);

/// Tracks whether donor reads are currently serving offline cached data.
final donorCacheStatusProvider =
    NotifierProvider<CacheStatusNotifier, CacheStatus>(CacheStatusNotifier.new);
