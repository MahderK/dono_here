import 'package:drift/drift.dart';

import '../../domain/models/blood_request.dart';
import '../../domain/models/donor_profile.dart';
import '../../domain/models/enums.dart';
import 'app_database.dart';
import 'local_cache_service.dart';

/// Drift-backed implementation of [LocalCacheService].
class DriftLocalCacheService implements LocalCacheService {
  DriftLocalCacheService(this._db);

  final AppDatabase _db;

  @override
  Future<void> cacheBloodRequests(
    List<BloodRequest> requests, {
    DateTime? cachedAt,
  }) async {
    if (requests.isEmpty) return;
    final timestamp = cachedAt ?? DateTime.now();
    await _db.upsertBloodRequestRows(
      requests.map((r) => _toBloodRequestCompanion(r, timestamp)).toList(),
    );
  }

  @override
  Future<void> upsertBloodRequest(
    BloodRequest request, {
    DateTime? cachedAt,
  }) async {
    final timestamp = cachedAt ?? DateTime.now();
    await _db.upsertBloodRequestRow(
      _toBloodRequestCompanion(request, timestamp),
    );
  }

  @override
  Future<CachedResult<List<BloodRequest>>?> getCachedBloodRequests() async {
    final rows = await _db.getAllBloodRequestRows();
    if (rows.isEmpty) return null;
    return CachedResult(
      data: rows.map(_toBloodRequest).toList(),
      cachedAt: _oldestTimestamp(rows.map((r) => r.cachedAt)),
    );
  }

  @override
  Future<CachedResult<List<BloodRequest>>?> getCachedOpenRequests() async {
    final rows = await _db.getBloodRequestRowsByStatus(RequestStatus.open.name);
    if (rows.isEmpty) return null;
    return CachedResult(
      data: rows.map(_toBloodRequest).toList(),
      cachedAt: _oldestTimestamp(rows.map((r) => r.cachedAt)),
    );
  }

  @override
  Future<CachedResult<List<BloodRequest>>?> getCachedRequestsByRequester(
    String requesterId,
  ) async {
    final rows = await _db.getBloodRequestRowsByRequester(requesterId);
    if (rows.isEmpty) return null;
    return CachedResult(
      data: rows.map(_toBloodRequest).toList(),
      cachedAt: _oldestTimestamp(rows.map((r) => r.cachedAt)),
    );
  }

  @override
  Future<CachedResult<BloodRequest>?> getCachedBloodRequestById(
    String id,
  ) async {
    final row = await _db.getBloodRequestRowById(id);
    if (row == null) return null;
    return CachedResult(
      data: _toBloodRequest(row),
      cachedAt: row.cachedAt.toUtc(),
    );
  }

  @override
  Future<void> cacheDonorProfiles(
    List<DonorProfile> profiles, {
    DateTime? cachedAt,
  }) async {
    if (profiles.isEmpty) return;
    final timestamp = cachedAt ?? DateTime.now();
    await _db.upsertDonorProfileRows(
      profiles.map((p) => _toDonorProfileCompanion(p, timestamp)).toList(),
    );
  }

  @override
  Future<void> upsertDonorProfile(
    DonorProfile profile, {
    DateTime? cachedAt,
  }) async {
    final timestamp = cachedAt ?? DateTime.now();
    await _db.upsertDonorProfileRow(
      _toDonorProfileCompanion(profile, timestamp),
    );
  }

  @override
  Future<CachedResult<List<DonorProfile>>?> getCachedDonorProfiles() async {
    final rows = await _db.getAllDonorProfileRows();
    if (rows.isEmpty) return null;
    return CachedResult(
      data: rows.map(_toDonorProfile).toList(),
      cachedAt: _oldestTimestamp(rows.map((r) => r.cachedAt)),
    );
  }

  @override
  Future<CachedResult<DonorProfile>?> getCachedDonorProfileByUserId(
    String userId,
  ) async {
    final row = await _db.getDonorProfileRowByUserId(userId);
    if (row == null) return null;
    return CachedResult(
      data: _toDonorProfile(row),
      cachedAt: row.cachedAt.toUtc(),
    );
  }

  @override
  Future<void> clearAll() async {
    await _db.deleteAllBloodRequestRows();
    await _db.deleteAllDonorProfileRows();
  }

  CachedBloodRequestsCompanion _toBloodRequestCompanion(
    BloodRequest r,
    DateTime cachedAt,
  ) {
    return CachedBloodRequestsCompanion(
      id: Value(r.id),
      requesterId: Value(r.requesterId),
      hospital: Value(r.hospital),
      area: Value(r.area),
      bloodTypeNeeded: Value(r.bloodTypeNeeded.name),
      unitsNeeded: Value(r.unitsNeeded),
      latitude: Value(r.latitude),
      longitude: Value(r.longitude),
      urgency: Value(r.urgency.name),
      status: Value(r.status.name),
      createdAt: Value(r.createdAt.toUtc()),
      cachedAt: Value(cachedAt.toUtc()),
    );
  }

  BloodRequest _toBloodRequest(CachedBloodRequest row) {
    return BloodRequest(
      id: row.id,
      requesterId: row.requesterId,
      hospital: row.hospital,
      area: row.area,
      bloodTypeNeeded: BloodType.values.byName(row.bloodTypeNeeded),
      unitsNeeded: row.unitsNeeded,
      latitude: row.latitude,
      longitude: row.longitude,
      urgency: RequestUrgency.values.byName(row.urgency),
      status: RequestStatus.values.byName(row.status),
      createdAt: row.createdAt.toUtc(),
    );
  }

  CachedDonorProfilesCompanion _toDonorProfileCompanion(
    DonorProfile p,
    DateTime cachedAt,
  ) {
    return CachedDonorProfilesCompanion(
      id: Value(p.id),
      userId: Value(p.userId),
      area: Value(p.area),
      bloodType: Value(p.bloodType.name),
      lastDonation: Value(p.lastDonation?.toUtc()),
      latitude: Value(p.latitude),
      longitude: Value(p.longitude),
      isAvailable: Value(p.isAvailable),
      isVisible: Value(p.isVisible),
      updatedAt: Value(p.updatedAt.toUtc()),
      cachedAt: Value(cachedAt.toUtc()),
    );
  }

  DonorProfile _toDonorProfile(CachedDonorProfile row) {
    return DonorProfile(
      id: row.id,
      userId: row.userId,
      area: row.area,
      bloodType: BloodType.values.byName(row.bloodType),
      lastDonation: row.lastDonation?.toUtc(),
      latitude: row.latitude,
      longitude: row.longitude,
      isAvailable: row.isAvailable,
      isVisible: row.isVisible,
      updatedAt: row.updatedAt.toUtc(),
    );
  }

  DateTime _oldestTimestamp(Iterable<DateTime> timestamps) {
    return timestamps.reduce((a, b) => a.isBefore(b) ? a : b).toUtc();
  }
}
