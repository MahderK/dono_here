import 'package:dono_here/core/providers/firestore_request_overrides.dart';
import 'package:dono_here/core/providers/local_storage_providers.dart';
import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/data/local/app_database.dart';
import 'package:dono_here/data/local/drift_local_cache_service.dart';
import 'package:dono_here/data/repositories/cached_blood_request_repository.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_firestore_adapter.dart';

void main() {
  test('requests are read from Firestore, not seed data', () async {
    final container = ProviderContainer(
      overrides: firestoreRequestOverrides(FakeFirestoreAdapter()),
    );
    addTearDown(container.dispose);

    final requests = await container
        .read(bloodRequestRepositoryProvider)
        .getOpenRequests();

    expect(requests, isEmpty);
  });

  test(
    'Firestore requests are wrapped in the Drift cache when active',
    () async {
      final adapter = FakeFirestoreAdapter();
      final db = AppDatabase.inMemory();
      final cache = DriftLocalCacheService(db);
      final container = ProviderContainer(
        overrides: [
          ...firestoreRequestOverrides(adapter),
          appDatabaseProvider.overrideWithValue(db),
          activeLocalCacheProvider.overrideWithValue(cache),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final repo = container.read(bloodRequestRepositoryProvider);
      expect(repo, isA<CachedBloodRequestRepository>());

      final request = BloodRequest(
        id: 'req-firestore-1',
        requesterId: 'user-1',
        hospital: 'Black Lion Hospital',
        area: 'Bole',
        bloodTypeNeeded: BloodType.oPositive,
        unitsNeeded: 1,
        latitude: 9.01,
        longitude: 38.76,
        urgency: RequestUrgency.medium,
        status: RequestStatus.open,
        createdAt: DateTime.utc(2026, 12, 23, 9),
      );

      await repo.saveRequest(request);
      expect(adapter.stored('bloodRequests', request.id), isNotNull);
      expect((await cache.getCachedOpenRequests())?.data, [request]);

      // Simulate going offline: reads fall back to the Drift copy and the
      // status notifier shown by the offline banner reports stale data.
      adapter.failWith = StateError('network unavailable');
      expect(await repo.getOpenRequests(), [request]);
      expect(container.read(bloodRequestCacheStatusProvider).isOffline, isTrue);
    },
  );
}
