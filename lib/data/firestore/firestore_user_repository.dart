import '../../domain/models/user.dart';
import '../../domain/repositories/user_repository.dart';
import 'firestore_adapter.dart';
import 'firestore_collections.dart';
import 'user_firestore_mapper.dart';

/// Users stored in Cloud Firestore, behind [UserRepository].
class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this._adapter);

  final FirestoreAdapter _adapter;

  static const String _collection = FirestoreCollections.users;

  @override
  Future<User?> getUser(String id) async {
    final data = await _adapter.getDocument(_collection, id);
    return data == null ? null : userFromFirestore(data);
  }

  @override
  Future<List<User>> getUsers() async {
    final documents = await _adapter.queryDocuments(_collection);
    return documents.map(userFromFirestore).toList();
  }

  @override
  Future<User> saveUser(User user) async {
    await _adapter.setDocument(_collection, user.id, userToFirestore(user));
    return user;
  }
}
