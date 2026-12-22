import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/user_repository.dart';
import 'firestore_document_store.dart';

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this._store);

  final FirestoreDocumentStore _store;
  static const _collection = 'users';

  @override
  Future<User?> getUser(String id) async {
    final data = await _store.get(_collection, id);
    return data == null ? null : _fromMap(id, data);
  }

  @override
  Future<List<User>> getUsers() async {
    final users = await _store.query(_collection);
    return users.map((data) => _fromMap(data['id'] as String, data)).toList();
  }

  @override
  Future<User> saveUser(User user) async {
    await _store.set(_collection, user.id, _toMap(user));
    return user;
  }

  static Map<String, dynamic> _toMap(User user) => {
    'id': user.id,
    'fullName': user.fullName,
    'email': user.email,
    'phoneNumber': user.phoneNumber,
    'role': user.role.name,
    'createdAt': Timestamp.fromDate(user.createdAt),
  };

  static User _fromMap(String id, Map<String, dynamic> data) {
    final roleName = data['role'] as String?;
    final role = UserRole.values.firstWhere(
      (value) => value.name == roleName,
      orElse: () => UserRole.donor,
    );
    final createdAtRaw = data['createdAt'];
    return User(
      id: id,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      role: role,
      createdAt: createdAtRaw is Timestamp
          ? createdAtRaw.toDate()
          : createdAtRaw is DateTime
          ? createdAtRaw
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
