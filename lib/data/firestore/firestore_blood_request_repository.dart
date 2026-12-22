import '../../domain/models/blood_request.dart';
import '../../domain/models/enums.dart';
import '../../domain/repositories/blood_request_repository.dart';
import 'firestore_adapter.dart';
import 'firestore_collections.dart';
import 'request_firestore_mappers.dart';

/// Blood requests stored in Cloud Firestore, behind [BloodRequestRepository].
///
/// `saveRequest` is both the create path and the update path (for example
/// marking a request fulfilled). Queries filter on one field and are sorted
/// here, newest first.
class FirestoreBloodRequestRepository implements BloodRequestRepository {
  FirestoreBloodRequestRepository(this._adapter);

  final FirestoreAdapter _adapter;

  static const String _collection = FirestoreCollections.bloodRequests;

  @override
  Future<BloodRequest?> getRequest(String id) async {
    final data = await _adapter.getDocument(_collection, id);
    return data == null ? null : bloodRequestFromFirestore(data);
  }

  @override
  Future<List<BloodRequest>> getOpenRequests() async {
    final documents = await _adapter.queryDocuments(
      _collection,
      where: {'status': RequestStatus.open.name},
    );
    return _newestFirst(documents);
  }

  @override
  Future<List<BloodRequest>> getRequestsByRequester(String requesterId) async {
    final documents = await _adapter.queryDocuments(
      _collection,
      where: {'requesterId': requesterId},
    );
    return _newestFirst(documents);
  }

  @override
  Future<BloodRequest> saveRequest(BloodRequest request) async {
    await _adapter.setDocument(
      _collection,
      request.id,
      bloodRequestToFirestore(request),
    );
    return request;
  }

  List<BloodRequest> _newestFirst(List<Map<String, dynamic>> documents) {
    final requests = documents.map(bloodRequestFromFirestore).toList();
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return requests;
  }
}
