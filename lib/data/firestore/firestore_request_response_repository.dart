import '../../domain/models/enums.dart';
import '../../domain/models/request_response.dart';
import '../../domain/repositories/request_response_repository.dart';
import 'firestore_adapter.dart';
import 'firestore_collections.dart';
import 'request_firestore_mappers.dart';

/// Donor responses to blood requests, stored in Cloud Firestore.
///
/// The document id is `response-<requestId>-<donorId>`, so one donor can never
/// create two responses to the same request: a second call returns the
/// existing response unchanged.
class FirestoreRequestResponseRepository implements RequestResponseRepository {
  FirestoreRequestResponseRepository(
    this._adapter, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final FirestoreAdapter _adapter;
  final DateTime Function() _clock;

  static const String _collection = FirestoreCollections.requestResponses;

  @override
  Future<List<RequestResponse>> getResponses(String requestId) async {
    final documents = await _adapter.queryDocuments(
      _collection,
      where: {'requestId': requestId},
    );
    final responses = documents.map(requestResponseFromFirestore).toList();
    responses.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return responses;
  }

  @override
  Future<RequestResponse> respondToRequest({
    required String requestId,
    required String donorId,
  }) async {
    final request = await _adapter.getDocument(
      FirestoreCollections.bloodRequests,
      requestId,
    );
    if (request == null) {
      throw StateError('Blood request not found: $requestId');
    }

    final id = 'response-$requestId-$donorId';
    final existing = await _adapter.getDocument(_collection, id);
    if (existing != null) return requestResponseFromFirestore(existing);
        if (request['status'] != 'open') {
      throw StateError('Blood request is no longer open: $requestId');
    }
    final response = RequestResponse(
      id: id,
      requestId: requestId,
      donorId: donorId,
      status: ResponseStatus.pending,
      createdAt: _clock(),
    );
    await _adapter.setDocument(
      _collection,
      id,
      requestResponseToFirestore(response),
    );
    return response;
  }
}
