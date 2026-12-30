import 'dart:io';

import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/data/matching_api/matching_api_exception.dart';
import 'package:dono_here/data/repositories/in_memory_matching_repository.dart';
import 'package:dono_here/data/repositories/in_memory_store.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/features/matching/presentation/providers/nearby_donors_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final t0 = DateTime.utc(2026, 1, 1);

  BloodRequest request() => BloodRequest(
    id: 'r1',
    requesterId: 'u1',
    hospital: 'H',
    area: 'Bole',
    bloodTypeNeeded: BloodType.oPositive,
    unitsNeeded: 1,
    latitude: 0,
    longitude: 0,
    urgency: RequestUrgency.medium,
    status: RequestStatus.open,
    createdAt: t0,
  );

  DonorProfile donor({
    required String id,
    required String area,
    required DateTime updatedAt,
    BloodType bloodType = BloodType.oPositive,
    bool isAvailable = true,
    bool isVisible = true,
  }) => DonorProfile(
    id: id,
    userId: 'u-$id',
    area: area,
    bloodType: bloodType,
    latitude: 0,
    longitude: 0,
    isAvailable: isAvailable,
    isVisible: isVisible,
    updatedAt: updatedAt,
  );

  String matchJson({
    required String id,
    required String area,
    required double rankScore,
    String bloodType = 'oPositive',
    bool isAvailable = true,
  }) =>
      '{"donor":{"id":"$id","userId":"u-$id","area":"$area",'
      '"bloodType":"$bloodType","latitude":9.01,"longitude":38.76,'
      '"isAvailable":$isAvailable,"isVisible":true,"lastDonation":null,'
      '"updatedAt":"2026-04-01T10:00:00.000Z"},'
      '"compatibility":"exact","distanceKm":1.2,'
      '"sameArea":true,"rankScore":$rankScore}';

  test('sortDonorSuggestions orders available, same area, then recency', () {
    final donors = [
      donor(id: 'unavailable', area: 'Bole', updatedAt: t0, isAvailable: false),
      donor(
        id: 'other-new',
        area: 'Piassa',
        updatedAt: t0.add(const Duration(days: 5)),
      ),
      donor(
        id: 'same-old',
        area: ' bole ',
        updatedAt: t0.add(const Duration(days: 1)),
      ),
      donor(
        id: 'same-new',
        area: 'Bole',
        updatedAt: t0.add(const Duration(days: 3)),
      ),
    ];

    final sorted = sortDonorSuggestions(request(), donors);

    expect(sorted.map((d) => d.id), [
      'same-new',
      'same-old',
      'other-new',
      'unavailable',
    ]);
  });

  test('nearbyDonorsProvider keeps compatible donors and filters incompatible ones', () async {
    // Request needs A+; O- and O+ and A+ are compatible, B+ is not.
    final aPlusRequest = BloodRequest(
      id: 'r-a+',
      requesterId: 'u1',
      hospital: 'H',
      area: 'Bole',
      bloodTypeNeeded: BloodType.aPositive,
      unitsNeeded: 1,
      latitude: 0,
      longitude: 0,
      urgency: RequestUrgency.medium,
      status: RequestStatus.open,
      createdAt: t0,
    );
    final store = InMemoryStore(
      bloodRequests: [aPlusRequest],
      donorProfiles: [
        donor(
          id: 'd-exact',
          area: 'Bole',
          updatedAt: t0,
          bloodType: BloodType.aPositive,
        ),
        donor(
          id: 'd-compatible',
          area: 'Piassa',
          updatedAt: t0.add(const Duration(days: 2)),
          bloodType: BloodType.oNegative,
        ),
        donor(
          id: 'd-unavailable',
          area: 'Bole',
          updatedAt: t0,
          isAvailable: false,
          bloodType: BloodType.oNegative,
        ),
        donor(
          id: 'd-invisible',
          area: 'Bole',
          updatedAt: t0,
          isVisible: false,
          bloodType: BloodType.oNegative,
        ),
        donor(
          id: 'd-incompatible',
          area: 'Bole',
          updatedAt: t0,
          bloodType: BloodType.bPositive,
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        inMemoryStoreProvider.overrideWithValue(store),
        matchingRepositoryProvider.overrideWith(
          (ref) => InMemoryMatchingRepository(ref.watch(inMemoryStoreProvider)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result = await container.read(nearbyDonorsProvider('r-a+').future);

    expect(result, isNotNull);
    expect(result!.request.id, 'r-a+');
    // Both exact (A+) and compatible (O-) donors are returned; incompatible (B+) is not.
    expect(
      result.donors.map((d) => d.id),
      containsAll(['d-exact', 'd-compatible']),
    );
    expect(result.donors.map((d) => d.id), isNot(contains('d-incompatible')));
    expect(result.donors.map((d) => d.id), isNot(contains('d-unavailable')));
    expect(result.donors.map((d) => d.id), isNot(contains('d-invisible')));
  });

  test('nearbyDonorsProvider returns null for an unknown request', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(nearbyDonorsProvider('nope').future), isNull);
  });

  test(
    'nearbyDonorsProvider preserves REST ranking and uses injected client',
    () async {
      http.Request? captured;
      final container = ProviderContainer(
        overrides: [
          inMemoryStoreProvider.overrideWithValue(
            InMemoryStore(bloodRequests: [request()]),
          ),
          httpClientProvider.overrideWithValue(
            MockClient((req) async {
              captured = req;
              return http.Response(
                '{"matches":['
                '${matchJson(id: 'second', area: 'Piassa', rankScore: 0.7)},'
                '${matchJson(id: 'first', area: 'Bole', rankScore: 0.98)}'
                ']}',
                200,
              );
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(nearbyDonorsProvider('r1').future);

      expect(captured!.url.path, '/v1/matching/donors');
      expect(result!.donors.map((d) => d.id), ['second', 'first']);
    },
  );

  test('nearbyDonorsProvider propagates typed REST errors', () async {
    final container = ProviderContainer(
      overrides: [
        inMemoryStoreProvider.overrideWithValue(
          InMemoryStore(bloodRequests: [request()]),
        ),
        httpClientProvider.overrideWithValue(
          MockClient((_) async => throw const SocketException('Offline')),
        ),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(
      nearbyDonorsProvider('r1'),
      (_, _) {},
    );
    addTearDown(subscription.close);

    await expectLater(
      container.read(nearbyDonorsProvider('r1').future),
      throwsA(isA<MatchingApiNetworkException>()),
    );
  });
}
