import 'package:cloud_firestore/cloud_firestore.dart';

/// Small Firestore boundary shared by repository implementations and fakes.
abstract interface class FirestoreDocumentStore {
  Future<Map<String, dynamic>?> get(String collection, String id);

  Future<List<Map<String, dynamic>>> query(
    String collection, {
    Map<String, Object?> equals = const {},
  });

  Future<void> set(String collection, String id, Map<String, dynamic> data);
}

class FirebaseFirestoreDocumentStore implements FirestoreDocumentStore {
  FirebaseFirestoreDocumentStore(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<Map<String, dynamic>?> get(String collection, String id) async {
    final snapshot = await firestore.collection(collection).doc(id).get();
    return snapshot.data();
  }

  @override
  Future<List<Map<String, dynamic>>> query(
    String collection, {
    Map<String, Object?> equals = const {},
  }) async {
    Query<Map<String, dynamic>> query = firestore.collection(collection);
    for (final entry in equals.entries) {
      query = query.where(entry.key, isEqualTo: entry.value);
    }
    final snapshot = await query.get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<void> set(String collection, String id, Map<String, dynamic> data) =>
      firestore.collection(collection).doc(id).set(data);
}
