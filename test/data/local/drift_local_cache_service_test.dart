import 'package:dono_here/data/local/app_database.dart';
import 'package:dono_here/data/local/drift_local_cache_service.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftLocalCacheService cache;

  final baseTime = DateTime.utc(2026, 12, 1, 10, 0);

  BloodRequest makeRequest({
    required String id,
    required String requesterId,
    RequestStatus status = RequestStatus.open,
    DateTime? createdAt,
  }) {
    return BloodRequest(
      id: id,
      requesterId: requesterId,
      hospital: 'Black Lion Hospital',
      area: 'Bole',
      bloodTypeNeeded: BloodType.oNegative,
      unitsNeeded: 2,
      latitude: 9.0192,
      longitude: 38.7525,
      urgency: RequestUrgency.critical,
      status: status,
      createdAt: createdAt ?? baseTime,
    );
  }

  DonorProfile makeDonor({
    required String id,
    required String userId,
    bool isAvailable = true,
  }) {
    return DonorProfile(
      id: id,
      userId: userId,
      area: 'Bole',
      bloodType: BloodType.oNegative,
      lastDonation: DateTime.utc(2026, 6, 1),
      latitude: 9.0192,
      longitude: 38.7525,
      isAvailable: isAvailable,
      isVisible: true,
      updatedAt: baseTime,
    );
  }

  setUp(() {
    db = AppDatabase.inMemory();
    cache = DriftLocalCacheService(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('caches and queries blood requests with timestamps', () async {
    final cachedAt = DateTime.utc(2026, 12, 1, 12, 0);
    final openReq = makeRequest(
      id: 'req-1',
      requesterId: 'user-1',
      createdAt: baseTime,
    );
    final fulfilledReq = makeRequest(
      id: 'req-2',
      requesterId: 'user-2',
      status: RequestStatus.fulfilled,
      createdAt: baseTime.add(const Duration(hours: 1)),
    );

    await cache.cacheBloodRequests([openReq, fulfilledReq], cachedAt: cachedAt);

    final all = await cache.getCachedBloodRequests();
    expect(all, isNotNull);
    expect(all!.data.map((r) => r.id), ['req-2', 'req-1']);
    expect(all.cachedAt, cachedAt);

    final openOnly = await cache.getCachedOpenRequests();
    expect(openOnly, isNotNull);
    expect(openOnly!.data, [openReq]);

    final byRequester = await cache.getCachedRequestsByRequester('user-1');
    expect(byRequester, isNotNull);
    expect(byRequester!.data, [openReq]);

    final byId = await cache.getCachedBloodRequestById('req-2');
    expect(byId?.data, fulfilledReq);
  });

  test('caches and updates donor profiles', () async {
    final cachedAt = DateTime.utc(2026, 12, 2, 8, 30);
    final donor = makeDonor(id: 'dp-1', userId: 'user-1');

    await cache.upsertDonorProfile(donor, cachedAt: cachedAt);
    final loaded = await cache.getCachedDonorProfileByUserId('user-1');
    expect(loaded?.data, donor);
    expect(loaded?.cachedAt, cachedAt);

    final updated = donor.copyWith(isAvailable: false);
    await cache.upsertDonorProfile(updated, cachedAt: cachedAt);
    final all = await cache.getCachedDonorProfiles();
    expect(all?.data, [updated]);
  });

  test('clearAll empties both cached tables', () async {
    await cache.upsertBloodRequest(
      makeRequest(id: 'req-1', requesterId: 'user-1'),
    );
    await cache.upsertDonorProfile(makeDonor(id: 'dp-1', userId: 'user-1'));

    await cache.clearAll();

    expect(await cache.getCachedBloodRequests(), isNull);
    expect(await cache.getCachedDonorProfiles(), isNull);
  });
}
