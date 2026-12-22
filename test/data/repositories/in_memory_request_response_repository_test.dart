import 'package:dono_here/data/repositories/in_memory_request_response_repository.dart';
import 'package:dono_here/data/repositories/in_memory_store.dart';
import 'package:dono_here/data/seed/seed_data.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

InMemoryRequestResponseRepository createRepository() {
  final seed = SeedData.sample();

  final store = InMemoryStore(
    users: seed.users,
    donorProfiles: seed.donorProfiles,
    bloodRequests: seed.bloodRequests,
    responses: seed.responses,
  );

  return InMemoryRequestResponseRepository(store);
}

void main() {
  test('creates a pending response with a deterministic ID', () async {
    final repository = createRepository();

    final response = await repository.respondToRequest(
      requestId: 'request-1',
      donorId: 'donor-1',
    );

    expect(response.id, 'response-request-1-donor-1');
    expect(response.requestId, 'request-1');
    expect(response.donorId, 'donor-1');
    expect(response.status, ResponseStatus.pending);
  });

  test('retrieves saved responses for a request', () async {
    final repository = createRepository();

    final savedResponse = await repository.respondToRequest(
      requestId: 'request-1',
      donorId: 'donor-1',
    );

    final responses = await repository.getResponses('request-1');

    expect(responses, hasLength(1));
    expect(responses.single, savedResponse);
  });

  test('responding twice does not create duplicate responses', () async {
    final repository = createRepository();

    final firstResponse = await repository.respondToRequest(
      requestId: 'request-1',
      donorId: 'donor-1',
    );

    final secondResponse = await repository.respondToRequest(
      requestId: 'request-1',
      donorId: 'donor-1',
    );

    final responses = await repository.getResponses('request-1');

    expect(responses, hasLength(1));
    expect(secondResponse.id, firstResponse.id);
    expect(secondResponse.createdAt, firstResponse.createdAt);
  });

  test('rejects responses to nonexistent blood requests', () async {
    final repository = createRepository();

    await expectLater(
      repository.respondToRequest(
        requestId: 'missing-request',
        donorId: 'donor-1',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('rejects responses from nonexistent donor profiles', () async {
    final repository = createRepository();

    await expectLater(
      repository.respondToRequest(
        requestId: 'request-1',
        donorId: 'missing-donor',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('returns an empty list when no responses exist', () async {
    final repository = createRepository();

    final responses = await repository.getResponses('unknown-request');

    expect(responses, isEmpty);
  });
}
