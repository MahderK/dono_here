import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dono_here/core/providers/local_storage_providers.dart';
import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/data/firestore/firestore_donor_repository.dart';
import 'package:dono_here/data/local/app_database.dart';
import 'package:dono_here/data/local/drift_local_cache_service.dart';
import 'package:dono_here/data/repositories/cached_donor_repository.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/repositories/donor_repository.dart';

import '../../helpers/fake_firestore_adapter.dart';

void main() {
  test('providers expose interface types backed by seeded data', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final donors = container.read(donorRepositoryProvider);

    expect(donors, isA<DonorRepository>());
    expect(
      (await donors.getAvailableDonors()).map((d) => d.id),
      contains('donor-1'),
    );
  });

  test('a Firestore donor remote is wrapped in the Drift cache', () async {
    final adapter = FakeFirestoreAdapter();
    final db = AppDatabase.inMemory();
    final cache = DriftLocalCacheService(db);
    final container = ProviderContainer(
      overrides: [
        // Same override shape used by main.dart for the production app.
        donorRemoteProvider.overrideWithValue(
          FirestoreDonorRepository(adapter),
        ),
        appDatabaseProvider.overrideWithValue(db),
        activeLocalCacheProvider.overrideWithValue(cache),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final donors = container.read(donorRepositoryProvider);
    expect(donors, isA<CachedDonorRepository>());

    final profile = DonorProfile(
      id: 'donor-firestore-1',
      userId: 'user-2',
      bloodType: BloodType.oPositive,
      area: 'Bole',
      latitude: 9.01,
      longitude: 38.76,
      isAvailable: true,
      isVisible: true,
      updatedAt: DateTime.utc(2026, 12, 23, 9),
    );

    await donors.saveDonorProfile(profile);
    expect(adapter.stored('donorProfiles', profile.id), isNotNull);
    expect(await donors.getAvailableDonors(), [profile]);

    adapter.failWith = StateError('network unavailable');
    expect(await donors.getAvailableDonors(), [profile]);
    expect(container.read(donorCacheStatusProvider).isOffline, isTrue);
  });
}
