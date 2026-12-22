import '../models/request_response.dart';

/// Stores and retrieves donor responses to blood requests.
abstract interface class RequestResponseRepository {
  Future<List<RequestResponse>> getResponses(String requestId);
  Future<RequestResponse> respondToRequest({
    required String requestId,
    required String donorId,
  });
}
