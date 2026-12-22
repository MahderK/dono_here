import 'package:dono_here/data/repositories/firestore_document_store.dart';
import 'package:dono_here/data/repositories/firestore_donor_repository.dart';
import 'package:dono_here/data/repositories/firestore_user_repository.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeFirestoreDocumentStore implements FirestoreDocumentStore {
  final Map<String, Map<String, Map<String, dynamic>>> collections = {};

  @override
  Future<Map<String, dynamic>?> get(String collection, String id) async =>
      collections[collection]?[id];

  @override
  Future<List<Map<String, dynamic>>> query(
    String collection, {
    Map<String, Object?> equals = const {},
  }) async {
    final docs =
        collections[collection]?.values ?? const <Map<String, dynamic>>[];
    return docs
        .where((data) => equals.entries.every((e) => data[e.key] == e.value))
        .toList();
  }

  @override
  Future<void> set(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    collections.putIfAbsent(collection, () => {})[id] = data;
  }
}

void main() {
  late FakeFirestoreDocumentStore store;
  late FirestoreDonorRepository donors;
  late FirestoreUserRepository users;

  setUp(() {
    store = FakeFirestoreDocumentStore();
    donors = FirestoreDonorRepository(store);
    users = FirestoreUserRepository(store);
  });

  test(
    'donor profile saves and reads back with approximate coordinates',
    () async {
      final profile = DonorProfile(
        id: 'donor-u1',
        userId: 'u1',
        area: 'Bole',
        bloodType: BloodType.oPositive,
        latitude: 9.0301,
        longitude: 38.7401,
        isAvailable: true,
        isVisible: true,
        updatedAt: DateTime.utc(2026, 12, 1),
      );

      final saved = await donors.saveDonorProfile(profile);
      final loaded = await donors.getDonorProfile(profile.id);

      expect(saved.latitude, 9.03);
      expect(loaded?.userId, 'u1');
      expect(loaded?.bloodType, BloodType.oPositive);
      expect(loaded?.longitude, 38.74);
    },
  );

  test('missing donor profile returns null', () async {
    expect(await donors.getByUserId('missing'), isNull);
    expect(await donors.getDonorProfile('missing'), isNull);
  });

  test('available donors filters unavailable and hidden profiles', () async {
    Future<void> add(String id, bool available, bool visible) =>
        store.set('donorProfiles', id, {
          'id': id,
          'userId': 'user-$id',
          'area': 'Bole',
          'bloodType': 'oPositive',
          'latitude': 9.03,
          'longitude': 38.74,
          'isAvailable': available,
          'isVisible': visible,
          'updatedAt': DateTime.utc(2026, 12, 1),
        });
    await add('visible', true, true);
    await add('unavailable', false, true);
    await add('hidden', true, false);

    expect((await donors.getAvailableDonors()).map((p) => p.id), ['visible']);
  });

  test('user saves and reads back', () async {
    final user = User(
      id: 'u1',
      fullName: 'Ada',
      email: 'ada@example.com',
      phoneNumber: '0911',
      role: UserRole.requester,
      createdAt: DateTime.utc(2026, 12, 1),
    );

    await users.saveUser(user);

    expect((await users.getUser('u1'))?.createdAt.toUtc(), user.createdAt);
    expect((await users.getUser('u1'))?.email, user.email);
    expect((await users.getUsers()).single.id, 'u1');
  });
}
