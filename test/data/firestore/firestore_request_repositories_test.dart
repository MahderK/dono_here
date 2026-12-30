import 'package:dono_here/data/firestore/firestore_blood_request_repository.dart';
import 'package:dono_here/data/firestore/firestore_collections.dart';
import 'package:dono_here/data/firestore/firestore_request_response_repository.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_firestore_adapter.dart';

BloodRequest _request(
  String id, {
  String requesterId = 'user-1',
  RequestStatus status = RequestStatus.open,
  DateTime? createdAt,
}) => BloodRequest(
  id: id,
  requesterId: requesterId,
  hospital: 'Tikur Anbessa',
  bloodTypeNeeded: BloodType.oPositive,
  unitsNeeded: 2,
  latitude: 9.03,
  longitude: 38.74,
  urgency: RequestUrgency.critical,
  status: status,
  createdAt: createdAt ?? DateTime(2026, 12, 1),
);

void main() {
  group('FirestoreBloodRequestRepository', () {
    late FakeFirestoreAdapter adapter;
    late FirestoreBloodRequestRepository repository;

    setUp(() {
      adapter = FakeFirestoreAdapter();
      repository = FirestoreBloodRequestRepository(adapter);
    });

    test('a saved request can be read back unchanged', () async {
      final request = _request('r1');

      await repository.saveRequest(request);

      expect(await repository.getRequest('r1'), request);
    });

    test(
      'the stored document has the fields the security rules need',
      () async {
        await repository.saveRequest(_request('r1'));

        final stored = adapter.stored(
          FirestoreCollections.bloodRequests,
          'r1',
        )!;
        expect(stored['id'], 'r1');
        expect(stored['requesterId'], 'user-1');
        expect(stored['status'], 'open');
        expect(stored['bloodTypeNeeded'], 'oPositive');
        expect(stored['unitsNeeded'], 2);
      },
    );

    test('a missing document returns null', () async {
      expect(await repository.getRequest('does-not-exist'), isNull);
    });

    test('open vs my requests are filtered and newest first', () async {
      await repository.saveRequest(
        _request('old', createdAt: DateTime(2026, 12, 1)),
      );
      await repository.saveRequest(
        _request('new', createdAt: DateTime(2026, 12, 5)),
      );
      await repository.saveRequest(_request('other', requesterId: 'user-2'));
      await repository.saveRequest(
        _request('done', status: RequestStatus.fulfilled),
      );

      final open = await repository.getOpenRequests();
      expect(open.map((r) => r.id), isNot(contains('done')));
      expect(open.first.id, 'new');

      final mine = await repository.getRequestsByRequester('user-1');
      expect(mine.map((r) => r.id), unorderedEquals(['new', 'old', 'done']));
      expect(mine.first.id, 'new');
    });

    test(
      'saving with status fulfilled removes it from open requests',
      () async {
        final request = _request('r1');
        await repository.saveRequest(request);
        await repository.saveRequest(
          request.copyWith(status: RequestStatus.fulfilled),
        );

        expect(
          (await repository.getRequest('r1'))!.status,
          RequestStatus.fulfilled,
        );
        expect(await repository.getOpenRequests(), isEmpty);
      },
    );

    test('a malformed document throws FormatException', () async {
      adapter.seed(FirestoreCollections.bloodRequests, 'bad', {
        'id': 'bad',
        'requesterId': 'user-1',
        'hospital': 'Black Lion',
        'status': 'not-a-status',
      });

      expect(repository.getRequest('bad'), throwsA(isA<FormatException>()));
    });

    test('data source errors are not swallowed', () async {
      adapter.failWith = Exception('offline');

      expect(repository.getOpenRequests(), throwsA(isA<Exception>()));
      expect(repository.saveRequest(_request('r1')), throwsA(isA<Exception>()));
    });
  });

  group('FirestoreRequestResponseRepository', () {
    late FakeFirestoreAdapter adapter;
    late FirestoreBloodRequestRepository requests;
    late FirestoreRequestResponseRepository responses;

    setUp(() async {
      adapter = FakeFirestoreAdapter();
      requests = FirestoreBloodRequestRepository(adapter);
      responses = FirestoreRequestResponseRepository(
        adapter,
        clock: () => DateTime(2026, 12, 10),
      );
      await requests.saveRequest(_request('r1'));
    });

    test(
      'responding writes a pending response that can be read back',
      () async {
        final saved = await responses.respondToRequest(
          requestId: 'r1',
          donorId: 'donor-1',
        );

        expect(saved.status, ResponseStatus.pending);
        expect(await responses.getResponses('r1'), [saved]);
        final stored = adapter.stored(
          FirestoreCollections.requestResponses,
          saved.id,
        )!;
        expect(stored['id'], saved.id);
        expect(stored['donorId'], 'donor-1');
      },
    );

    test('a duplicate response returns the existing one', () async {
      final first = await responses.respondToRequest(
        requestId: 'r1',
        donorId: 'donor-1',
      );
      final second = await responses.respondToRequest(
        requestId: 'r1',
        donorId: 'donor-1',
      );

      expect(second, first);
      expect(await responses.getResponses('r1'), hasLength(1));
    });

    test('responses are listed per request', () async {
      await requests.saveRequest(_request('r2'));
      await responses.respondToRequest(requestId: 'r1', donorId: 'donor-1');
      await responses.respondToRequest(requestId: 'r1', donorId: 'donor-2');
      await responses.respondToRequest(requestId: 'r2', donorId: 'donor-1');

      expect(await responses.getResponses('r1'), hasLength(2));
      expect(await responses.getResponses('r2'), hasLength(1));
    });

    test('a fulfilled request rejects new responses', () async {
      await requests.saveRequest(
        _request('closed', status: RequestStatus.fulfilled),
      );

      await expectLater(
        responses.respondToRequest(requestId: 'closed', donorId: 'donor-1'),
        throwsA(isA<StateError>()),
      );
      expect(await responses.getResponses('closed'), isEmpty);
    });

    test('responding to a missing request throws StateError', () async {
      expect(
        responses.respondToRequest(requestId: 'nope', donorId: 'donor-1'),
        throwsA(isA<StateError>()),
      );
    });

    test('data source errors are not swallowed', () async {
      adapter.failWith = Exception('permission denied');

      expect(responses.getResponses('r1'), throwsA(isA<Exception>()));
    });
  });
}
