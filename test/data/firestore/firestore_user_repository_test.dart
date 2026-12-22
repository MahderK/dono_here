import 'package:dono_here/data/firestore/firestore_user_repository.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_firestore_adapter.dart';

User _user(String id, {UserRole role = UserRole.donor}) => User(
  id: id,
  fullName: 'User $id',
  email: '$id@example.com',
  phoneNumber: '0911000000',
  role: role,
  createdAt: DateTime.utc(2026, 1, 1),
);

void main() {
  late FakeFirestoreAdapter adapter;
  late FirestoreUserRepository repository;

  setUp(() {
    adapter = FakeFirestoreAdapter();
    repository = FirestoreUserRepository(adapter);
  });

  test('a saved user can be read back', () async {
    final user = _user('u1', role: UserRole.requester);

    expect(await repository.saveUser(user), user);
    expect(await repository.getUser('u1'), user);
  });

  test('a missing user reads back as null', () async {
    expect(await repository.getUser('nope'), isNull);
  });

  test('getUsers returns every saved user', () async {
    await repository.saveUser(_user('u1'));
    await repository.saveUser(_user('u2'));

    final users = await repository.getUsers();

    expect(users.map((u) => u.id), unorderedEquals(['u1', 'u2']));
  });

  test('saving the same id again replaces the user', () async {
    await repository.saveUser(_user('u1'));
    await repository.saveUser(_user('u1').copyWith(fullName: 'New Name'));

    expect(await repository.getUsers(), hasLength(1));
    expect((await repository.getUser('u1'))!.fullName, 'New Name');
  });

  test('an adapter failure is passed on, not hidden', () async {
    adapter.failWith = StateError('permission denied');

    await expectLater(repository.getUser('u1'), throwsA(isA<StateError>()));
  });
}
