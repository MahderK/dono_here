/// The only door to Cloud Firestore.
///
/// Repositories talk to this tiny interface, never to `cloud_firestore`
/// directly. The real implementation (a thin wrapper around FirebaseFirestore)
/// is added when the Firebase setup is merged; tests use an in-memory fake.
///
/// Documents are plain maps. Every document also stores its own `id` field.
abstract interface class FirestoreAdapter {
  /// One document by id, or null when it does not exist.
  Future<Map<String, dynamic>?> getDocument(String collection, String id);

  /// All documents of a collection whose fields equal every entry of [where]
  /// (no filter when [where] is empty).
  Future<List<Map<String, dynamic>>> queryDocuments(
    String collection, {
    Map<String, Object?> where = const {},
  });

  /// Creates the document, or replaces it completely if it already exists.
  Future<void> setDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  );
}
