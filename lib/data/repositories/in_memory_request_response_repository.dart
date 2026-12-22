import '../../domain/models/enums.dart';
import '../../domain/models/request_response.dart';
import '../../domain/repositories/request_response_repository.dart';
import 'in_memory_store.dart';

class InMemoryRequestResponseRepository implements RequestResponseRepository {
  InMemoryRequestResponseRepository(this._store);

  final InMemoryStore _store;

  @override
  Future<List<RequestResponse>> getResponses(String requestId) async => _store
      .responses
      .values
      .where((response) => response.requestId == requestId)
      .toList();

  @override
  Future<RequestResponse> respondToRequest({
    required String requestId,
    required String donorId,
  }) async {
    // Check that the blood request exists.
    if (!_store.bloodRequests.containsKey(requestId)) {
      throw StateError('Blood request not found: $requestId');
    }

    // Check that the donor profile exists.
    if (!_store.donorProfiles.containsKey(donorId)) {
      throw StateError('Donor profile not found: $donorId');
    }

    // Create a unique ID for this donor's response to this request.
    final id = 'response-$requestId-$donorId';

    // If the donor already responded, return the original response.
    final existing = _store.responses[id];

    if (existing != null) {
      return existing;
    }

    // Otherwise, create a new response.
    final response = RequestResponse(
      id: id,
      requestId: requestId,
      donorId: donorId,
      status: ResponseStatus.pending,
      createdAt: DateTime.now(),
    );

    // Save the response in memory.
    _store.responses[response.id] = response;

    return response;
  }
}
