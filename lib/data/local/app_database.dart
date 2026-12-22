import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Cached blood request rows stored locally for offline/restart reads.
class CachedBloodRequests extends Table {
  TextColumn get id => text()();
  TextColumn get requesterId => text()();
  TextColumn get hospital => text()();
  TextColumn get area => text().withDefault(const Constant(''))();
  TextColumn get bloodTypeNeeded => text()();
  IntColumn get unitsNeeded => integer()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get urgency => text()();
  TextColumn get status => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cached donor profile rows stored locally for offline/restart reads.
class CachedDonorProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get area => text()();
  TextColumn get bloodType => text()();
  DateTimeColumn get lastDonation => dateTime().nullable()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  BoolColumn get isAvailable => boolean()();
  BoolColumn get isVisible => boolean()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Drift database storing minimal cached listings for offline/restart support.
///
/// No business logic belongs in this layer; repositories interact with it via
/// `LocalCacheService`.
@DriftDatabase(tables: [CachedBloodRequests, CachedDonorProfiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Creates an isolated in-memory database for unit/widget tests.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'dono_here_cache');
  }

  @override
  int get schemaVersion => 1;

  // --- Blood request table helpers ---

  Future<void> upsertBloodRequestRow(CachedBloodRequestsCompanion row) {
    return into(cachedBloodRequests).insertOnConflictUpdate(row);
  }

  Future<void> upsertBloodRequestRows(
    List<CachedBloodRequestsCompanion> rows,
  ) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(cachedBloodRequests, rows);
    });
  }

  Future<List<CachedBloodRequest>> getAllBloodRequestRows() {
    return (select(
      cachedBloodRequests,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
  }

  Future<List<CachedBloodRequest>> getBloodRequestRowsByStatus(String status) {
    return (select(cachedBloodRequests)
          ..where((t) => t.status.equals(status))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<List<CachedBloodRequest>> getBloodRequestRowsByRequester(
    String requesterId,
  ) {
    return (select(cachedBloodRequests)
          ..where((t) => t.requesterId.equals(requesterId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<CachedBloodRequest?> getBloodRequestRowById(String id) {
    return (select(
      cachedBloodRequests,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> deleteAllBloodRequestRows() {
    return delete(cachedBloodRequests).go();
  }

  // --- Donor profile table helpers ---

  Future<void> upsertDonorProfileRow(CachedDonorProfilesCompanion row) {
    return into(cachedDonorProfiles).insertOnConflictUpdate(row);
  }

  Future<void> upsertDonorProfileRows(
    List<CachedDonorProfilesCompanion> rows,
  ) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(cachedDonorProfiles, rows);
    });
  }

  Future<List<CachedDonorProfile>> getAllDonorProfileRows() {
    return select(cachedDonorProfiles).get();
  }

  Future<CachedDonorProfile?> getDonorProfileRowByUserId(String userId) {
    return (select(
      cachedDonorProfiles,
    )..where((t) => t.userId.equals(userId))).getSingleOrNull();
  }

  Future<int> deleteAllDonorProfileRows() {
    return delete(cachedDonorProfiles).go();
  }
}
