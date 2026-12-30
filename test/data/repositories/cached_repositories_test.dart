import 'package:dono_here/core/widgets/stale_cache_banner.dart';
import 'package:dono_here/data/local/app_database.dart';
import 'package:dono_here/data/local/cache_status.dart';
import 'package:dono_here/data/local/drift_local_cache_service.dart';
import 'package:dono_here/data/repositories/cached_blood_request_repository.dart';
import 'package:dono_here/data/repositories/cached_donor_repository.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/repositories/blood_request_repository.dart';
import 'package:dono_here/domain/repositories/donor_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeBloodRequestRepo implements BloodRequestRepository {
  _FakeBloodRequestRepo({this.items = const [], this.shouldThrow = false});

  List<BloodRequest> items;
  bool shouldThrow;

  @override
  Future<List<BloodRequest>> getOpenRequests() async {
    if (shouldThrow) throw StateError('network down');
    return items.where((r) => r.status == RequestStatus.open).toList();
  }

  @override
  Future<BloodRequest?> getRequest(String id) async {
    if (shouldThrow) throw StateError('network down');
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<BloodRequest>> getRequestsByRequester(String requesterId) async {
    if (shouldThrow) throw StateError('network down');
    return items.where((r) => r.requesterId == requesterId).toList();
  }

  @override
  Future<BloodRequest> saveRequest(BloodRequest request) async {
    if (shouldThrow) throw StateError('network down');
    items = [...items.where((r) => r.id != request.id), request];
    return request;
  }
}

class _FakeDonorRepo implements DonorRepository {
  _FakeDonorRepo({this.items = const [], this.shouldThrow = false});

  List<DonorProfile> items;
  bool shouldThrow;

  @override
  Future<List<DonorProfile>> getAvailableDonors() async {
    if (shouldThrow) throw StateError('network down');
    return items.where((d) => d.isAvailable && d.isVisible).toList();
  }

  @override
  Future<DonorProfile?> getByUserId(String userId) async {
    if (shouldThrow) throw StateError('network down');
    for (final item in items) {
      if (item.userId == userId) return item;
    }
    return null;
  }

  @override
  Future<DonorProfile?> getDonorProfile(String id) async {
    if (shouldThrow) throw StateError('network down');
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<DonorProfile> saveDonorProfile(DonorProfile profile) async {
    if (shouldThrow) throw StateError('network down');
    items = [...items.where((d) => d.id != profile.id), profile];
    return profile;
  }
}

void main() {
  late AppDatabase db;
  late DriftLocalCacheService cache;

  final fixedTime = DateTime.utc(2026, 12, 10, 9, 0);
  final sampleRequest = BloodRequest(
    id: 'req-1',
    requesterId: 'user-1',
    hospital: 'Black Lion Hospital',
    area: 'Bole',
    bloodTypeNeeded: BloodType.oPositive,
    unitsNeeded: 2,
    latitude: 9.03,
    longitude: 38.74,
    urgency: RequestUrgency.critical,
    status: RequestStatus.open,
    createdAt: fixedTime,
  );
  final sampleDonor = DonorProfile(
    id: 'dp-1',
    userId: 'user-2',
    area: 'Kazanchis',
    bloodType: BloodType.oPositive,
    latitude: 9.02,
    longitude: 38.76,
    isAvailable: true,
    isVisible: true,
    updatedAt: fixedTime,
  );

  setUp(() {
    db = AppDatabase.inMemory();
    cache = DriftLocalCacheService(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('CachedBloodRequestRepository', () {
    test(
      'caches on remote success and falls back with offline status',
      () async {
        final statuses = <CacheStatus>[];
        final remote = _FakeBloodRequestRepo(items: [sampleRequest]);
        final repo = CachedBloodRequestRepository(
          remote: remote,
          cache: cache,
          onStatusChanged: statuses.add,
          clock: () => fixedTime,
        );

        final live = await repo.getOpenRequests();
        expect(live, [sampleRequest]);
        expect(statuses.last.isOffline, isFalse);

        // Simulate network failure — should serve cached data and mark offline.
        remote.shouldThrow = true;
        final fallback = await repo.getOpenRequests();
        expect(fallback, [sampleRequest]);
        expect(statuses.last.isOffline, isTrue);
        expect(statuses.last.lastCachedAt, fixedTime);

        final byRequester = await repo.getRequestsByRequester('user-1');
        expect(byRequester, [sampleRequest]);

        final byId = await repo.getRequest('req-1');
        expect(byId, sampleRequest);
      },
    );

    test('rethrows remote error on cache miss', () async {
      final remote = _FakeBloodRequestRepo(shouldThrow: true);
      final repo = CachedBloodRequestRepository(remote: remote, cache: cache);

      await expectLater(repo.getOpenRequests(), throwsA(isA<StateError>()));
      await expectLater(
        repo.getRequestsByRequester('missing'),
        throwsA(isA<StateError>()),
      );
      await expectLater(repo.getRequest('missing'), throwsA(isA<StateError>()));
    });

    test('saved request survives simulated app restart', () async {
      final firstRemote = _FakeBloodRequestRepo();
      final firstRepo = CachedBloodRequestRepository(
        remote: firstRemote,
        cache: cache,
        clock: () => fixedTime,
      );
      await firstRepo.saveRequest(sampleRequest);

      // New repository instance with an offline remote reads from the same DB.
      final secondRepo = CachedBloodRequestRepository(
        remote: _FakeBloodRequestRepo(shouldThrow: true),
        cache: cache,
      );
      expect(await secondRepo.getOpenRequests(), [sampleRequest]);
    });
  });

  group('CachedDonorRepository', () {
    test(
      'caches on remote success and falls back with offline status',
      () async {
        final statuses = <CacheStatus>[];
        final remote = _FakeDonorRepo(items: [sampleDonor]);
        final repo = CachedDonorRepository(
          remote: remote,
          cache: cache,
          onStatusChanged: statuses.add,
          clock: () => fixedTime,
        );

        expect(await repo.getAvailableDonors(), [sampleDonor]);
        expect(statuses.last.isOffline, isFalse);

        remote.shouldThrow = true;
        expect(await repo.getAvailableDonors(), [sampleDonor]);
        expect(statuses.last.isOffline, isTrue);
        expect(statuses.last.lastCachedAt, fixedTime);
        expect(await repo.getByUserId('user-2'), sampleDonor);
        expect(await repo.getDonorProfile('dp-1'), sampleDonor);
      },
    );

    test('rethrows remote error on cache miss', () async {
      final remote = _FakeDonorRepo(shouldThrow: true);
      final repo = CachedDonorRepository(remote: remote, cache: cache);

      await expectLater(repo.getAvailableDonors(), throwsA(isA<StateError>()));
      await expectLater(
        repo.getByUserId('missing'),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        repo.getDonorProfile('missing'),
        throwsA(isA<StateError>()),
      );
    });
  });

  testWidgets('StaleCacheBanner renders only when offline', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const StaleCacheBanner(status: CacheStatus.live()),
              StaleCacheBanner(
                status: CacheStatus.offline(lastCachedAt: fixedTime),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.text('Offline — showing cached data saved 2026-12-10'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
  });
}
