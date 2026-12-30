import 'package:dono_here/data/firestore/firestore_adapter.dart';

/// In-memory stand-in for Cloud Firestore, used by repository tests.
/// It copies maps on the way in and out, like a real remote database would.
class FakeFirestoreAdapter implements FirestoreAdapter {
  final Map<String, Map<String, Map<String, dynamic>>> _data = {};

  /// When set, every call throws this (simulates offline / permission errors).
  Object? failWith;

  void _throwIfFailing() {
    final error = failWith;
    if (error != null) throw error;
  }

  /// Puts a raw document in place without going through a repository.
  void seed(String collection, String id, Map<String, dynamic> data) {
    _data.putIfAbsent(collection, () => {})[id] = Map.of(data);
  }

  /// What is really stored (for asserting on the exact saved values).
  Map<String, dynamic>? stored(String collection, String id) {
    final document = _data[collection]?[id];
    return document == null ? null : Map.of(document);
  }

  @override
  Future<Map<String, dynamic>?> getDocument(
    String collection,
    String id,
  ) async {
    _throwIfFailing();
    return stored(collection, id);
  }

  @override
  Future<List<Map<String, dynamic>>> queryDocuments(
    String collection, {
    Map<String, Object?> where = const {},
  }) async {
    _throwIfFailing();
    final documents =
        _data[collection]?.values ?? const <Map<String, dynamic>>[];
    return documents
        .where(
          (document) => where.entries.every(
            (entry) => document[entry.key] == entry.value,
          ),
        )
        .map((document) => Map<String, dynamic>.of(document))
        .toList();
  }

  @override
  Future<void> setDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    _throwIfFailing();
    seed(collection, id, data);
  }
}
