import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dono_here/data/matching_api/matching_api_exception.dart';
import 'package:dono_here/data/repositories/rest_matching_repository.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

BloodRequest _request() => BloodRequest(
  id: 'request-1',
  requesterId: 'user-1',
  hospital: 'Tikur Anbessa',
  area: 'Bole',
  bloodTypeNeeded: BloodType.oPositive,
  unitsNeeded: 2,
  latitude: 9.03,
  longitude: 38.74,
  urgency: RequestUrgency.critical,
  status: RequestStatus.open,
  createdAt: DateTime.utc(2026, 4, 1, 9, 30),
);

Future<String> _successBody() =>
    File('test/fixtures/matching_donors_success.json').readAsString();

void main() {
  group('RestMatchingRepository.findDonorsFor', () {
    test(
      'posts the #28 contract and maps the ranked response to domain',
      () async {
        http.Request? captured;
        final repository = RestMatchingRepository(
          baseUrl: 'https://api.example.com/base/',
          client: MockClient((request) async {
            captured = request;
            return http.Response(await _successBody(), 200);
          }),
        );

        final donors = await repository.findDonorsFor(_request());

        expect(captured, isNotNull);
        expect(captured!.method, 'POST');
        expect(
          captured!.url.toString(),
          'https://api.example.com/base/v1/matching/donors',
        );
        expect(captured!.headers['Content-Type'], 'application/json');
        expect(captured!.headers['Accept'], 'application/json');

        final body = jsonDecode(captured!.body) as Map<String, dynamic>;
        expect(body['limit'], 20);
        final requestJson = body['request'] as Map<String, dynamic>;
        expect(requestJson['id'], 'request-1');
        expect(requestJson['requesterId'], 'user-1');
        expect(requestJson['bloodTypeNeeded'], 'oPositive');
        expect(requestJson['unitsNeeded'], 2);
        expect(requestJson['hospital'], 'Tikur Anbessa');
        expect(requestJson['area'], 'Bole');
        expect(requestJson['latitude'], 9.03);
        expect(requestJson['longitude'], 38.74);
        expect(requestJson['urgency'], 'critical');
        expect(requestJson['status'], 'open');
        expect(requestJson['createdAt'], '2026-04-01T09:30:00.000Z');

        expect(donors, hasLength(1));
        expect(donors.single.id, 'donor-1');
        expect(donors.single.userId, 'user-2');
        expect(donors.single.bloodType, BloodType.oPositive);
        expect(donors.single.area, 'Bole');
        expect(donors.single.isAvailable, isTrue);
        expect(donors.single.isVisible, isTrue);
        expect(donors.single.updatedAt, DateTime.utc(2026, 4, 1, 10, 0));
      },
    );

    test('returns an empty list for an empty matches response', () async {
      final repository = RestMatchingRepository(
        client: MockClient((_) async => http.Response('{"matches": []}', 200)),
      );

      expect(await repository.findDonorsFor(_request()), isEmpty);
    });

    test('maps non-2xx responses to MatchingApiHttpException', () async {
      final repository = RestMatchingRepository(
        client: MockClient(
          (_) async => http.Response(
            '{"error":{"code":"invalid_request",'
            '"message":"bloodTypeNeeded is required"}}',
            400,
          ),
        ),
      );

      await expectLater(
        repository.findDonorsFor(_request()),
        throwsA(
          isA<MatchingApiHttpException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.message,
                'message',
                'bloodTypeNeeded is required',
              )
              .having(
                (e) => e.userMessage,
                'userMessage',
                'Could not load matching donors. Please try again.',
              ),
        ),
      );
    });

    test('server errors expose an actionable user message', () async {
      final repository = RestMatchingRepository(
        client: MockClient(
          (_) async => http.Response('{"error":{"code":"server_error"}}', 503),
        ),
      );

      await expectLater(
        repository.findDonorsFor(_request()),
        throwsA(
          isA<MatchingApiHttpException>().having(
            (e) => e.userMessage,
            'userMessage',
            'Matching service is unavailable right now. Please try again.',
          ),
        ),
      );
    });

    test('maps malformed JSON to MatchingApiBadResponseException', () async {
      final repository = RestMatchingRepository(
        client: MockClient((_) async => http.Response('not json', 200)),
      );

      await expectLater(
        repository.findDonorsFor(_request()),
        throwsA(isA<MatchingApiBadResponseException>()),
      );
    });

    test(
      'maps unexpected JSON shapes to MatchingApiBadResponseException',
      () async {
        final repository = RestMatchingRepository(
          client: MockClient(
            (_) async => http.Response('{"matches":[{"donor":{}}]}', 200),
          ),
        );

        await expectLater(
          repository.findDonorsFor(_request()),
          throwsA(isA<MatchingApiBadResponseException>()),
        );
      },
    );

    test('maps timeouts to MatchingApiTimeoutException', () async {
      final completer = Completer<http.Response>();
      final repository = RestMatchingRepository(
        client: MockClient((_) => completer.future),
        timeout: const Duration(milliseconds: 10),
      );

      await expectLater(
        repository.findDonorsFor(_request()),
        throwsA(
          isA<MatchingApiTimeoutException>().having(
            (e) => e.userMessage,
            'userMessage',
            'Finding donors is taking too long. Please try again.',
          ),
        ),
      );
    });

    test(
      'maps socket and client failures to MatchingApiNetworkException',
      () async {
        final socketRepo = RestMatchingRepository(
          client: MockClient(
            (_) async => throw const SocketException('Network is unreachable'),
          ),
        );
        await expectLater(
          socketRepo.findDonorsFor(_request()),
          throwsA(isA<MatchingApiNetworkException>()),
        );

        final clientRepo = RestMatchingRepository(
          client: MockClient(
            (_) async => throw http.ClientException('Connection refused'),
          ),
        );
        await expectLater(
          clientRepo.findDonorsFor(_request()),
          throwsA(isA<MatchingApiNetworkException>()),
        );
      },
    );

    test('maps a bad base URL to MatchingApiNetworkException', () async {
      final repository = RestMatchingRepository(
        baseUrl: 'not a uri',
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      await expectLater(
        repository.findDonorsFor(_request()),
        throwsA(isA<MatchingApiNetworkException>()),
      );
    });
  });
}
