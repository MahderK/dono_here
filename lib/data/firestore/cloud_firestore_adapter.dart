
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_adapter.dart';

/// The real [FirestoreAdapter], a thin wrapper around [FirebaseFirestore].
class CloudFirestoreAdapter implements FirestoreAdapter {
  CloudFirestoreAdapter(this._firestore);

  final FirebaseFirestore _firestore;

  /// Stops the Save button from spinning forever with no connection.
  static const Duration _timeout = Duration(seconds: 10);

  @override
  Future<Map<String, dynamic>?> getDocument(
    String collection,
    String id,
  ) async {
    final snapshot = await _firestore
        .collection(collection)
        .doc(id)
        .get()
        .timeout(_timeout);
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
    final snapshot = await query.get().timeout(_timeout);
    return snapshot.docs.map((document) => document.data()).toList();
  }

  @override
  Future<void> setDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) {
    return _firestore.collection(collection).doc(id).set(data).timeout(_timeout);
  }
}
