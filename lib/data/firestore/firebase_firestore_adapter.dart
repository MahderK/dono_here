import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_adapter.dart';

/// The real [FirestoreAdapter]: a thin wrapper around [FirebaseFirestore].
///
/// Repositories never see `cloud_firestore`; they only talk to the adapter
/// interface. Tests use `FakeFirestoreAdapter` instead.
class FirebaseFirestoreAdapter implements FirestoreAdapter {
  FirebaseFirestoreAdapter(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<Map<String, dynamic>?> getDocument(
    String collection,
    String id,
  ) async {
    final snapshot = await _firestore.collection(collection).doc(id).get();
    return snapshot.data();
  }

  @override
  Future<List<Map<String, dynamic>>> queryDocuments(
    String collection, {
    Map<String, Object?> where = const {},
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection(collection);
    for (final entry in where.entries) {
      query = query.where(entry.key, isEqualTo: entry.value);
    }
    final snapshot = await query.get();
    return [for (final document in snapshot.docs) document.data()];
  }

  @override
  Future<void> setDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) => _firestore.collection(collection).doc(id).set(data);
}
