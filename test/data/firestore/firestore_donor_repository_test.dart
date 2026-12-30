import 'package:dono_here/data/firestore/firestore_collections.dart';
import 'package:dono_here/data/firestore/firestore_donor_repository.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_firestore_adapter.dart';

DonorProfile _profile({
  String id = 'donor-1',
  String userId = 'user-1',
  String area = 'Bole',
  bool isAvailable = true,
  bool isVisible = true,
  double latitude = 9.0300,
  double longitude = 38.7400,
}) => DonorProfile(
  id: id,
  userId: userId,
  area: area,
  bloodType: BloodType.oPositive,
  lastDonation: DateTime.utc(2026, 11, 20),
  latitude: latitude,
  longitude: longitude,
  isAvailable: isAvailable,
  isVisible: isVisible,
  updatedAt: DateTime.utc(2026, 12, 1),
);

void main() {
  late FakeFirestoreAdapter adapter;
  late FirestoreDonorRepository repository;

  setUp(() {
    adapter = FakeFirestoreAdapter();
    repository = FirestoreDonorRepository(adapter);
  });

  test('saved profile can be read back by id and by user id', () async {
    final profile = _profile();

    final saved = await repository.saveDonorProfile(profile);

    expect(saved, profile);
    expect(await repository.getDonorProfile('donor-1'), profile);
    expect(await repository.getByUserId('user-1'), profile);
  });

  test('saving the same id again replaces the profile', () async {
    await repository.saveDonorProfile(_profile(area: 'Bole'));
    await repository.saveDonorProfile(_profile(area: 'Piassa'));

    expect((await repository.getDonorProfile('donor-1'))!.area, 'Piassa');
    expect(await repository.getAvailableDonors(), hasLength(1));
  });

  test('a missing profile reads back as null', () async {
    expect(await repository.getDonorProfile('nope'), isNull);
    expect(await repository.getByUserId('nope'), isNull);
  });

  test(
    'getAvailableDonors leaves out unavailable and invisible donors',
    () async {
      await repository.saveDonorProfile(_profile(id: 'ok', userId: 'u1'));
      await repository.saveDonorProfile(
        _profile(id: 'busy', userId: 'u2', isAvailable: false),
      );
      await repository.saveDonorProfile(
        _profile(id: 'hidden', userId: 'u3', isVisible: false),
      );

      final donors = await repository.getAvailableDonors();

      expect(donors.map((d) => d.id), ['ok']);
    },
  );

  test(
    'requesters get an approximate location, the owner the exact one',
    () async {
      await repository.saveDonorProfile(
        _profile(latitude: 9.03456, longitude: 38.74999),
      );

      final listed = (await repository.getAvailableDonors()).single;
      expect(listed.latitude, 9.03);
      expect(listed.longitude, 38.75);

      final own = (await repository.getByUserId('user-1'))!;
      expect(own.latitude, 9.03456);
      expect(own.longitude, 38.74999);

      // The exact location is what is stored.
      final raw = adapter.stored(
        FirestoreCollections.donorProfiles,
        'donor-1',
      )!;
      expect(raw['latitude'], 9.03456);
    },
  );

  test('an adapter failure is passed on, not hidden', () async {
    adapter.failWith = StateError('offline');

    await expectLater(
      repository.getByUserId('user-1'),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      repository.saveDonorProfile(_profile()),
      throwsA(isA<StateError>()),
    );
  });

  test('a corrupt document throws a FormatException', () async {
    adapter.seed(FirestoreCollections.donorProfiles, 'bad', {
      'id': 'bad',
      'userId': 'u',
      'area': 'Bole',
      'bloodType': 'not-a-type',
      'latitude': 9.0,
      'longitude': 38.7,
      'isAvailable': true,
      'isVisible': true,
      'updatedAt': '2026-12-01T00:00:00.000Z',
    });

    await expectLater(
      repository.getDonorProfile('bad'),
      throwsA(isA<FormatException>()),
    );
  });
}
