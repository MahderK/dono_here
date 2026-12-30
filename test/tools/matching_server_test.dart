import 'dart:convert';
import 'dart:io';

import 'package:dono_here/data/repositories/rest_matching_repository.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../tools/matching_server.dart';
import '../../tools/matching_service.dart';

List<Map<String, dynamic>> _sampleDonors() => MatchingService.parseDonors([
      {
        'id': 'donor-exact',
        'userId': 'u1',
        'area': 'Bole',
        'bloodType': 'oPositive',
        'latitude': 9.01,
        'longitude': 38.76,
        'isAvailable': true,
        'isVisible': true,
        'updatedAt': '2026-01-10T00:00:00.000Z',
      },
      {
        'id': 'donor-universal',
        'userId': 'u2',
        'area': 'Piassa',
        'bloodType': 'oNegative',
        'latitude': 9.032,
        'longitude': 38.75,
        'isAvailable': true,
        'isVisible': true,
        'updatedAt': '2026-01-10T00:00:00.000Z',
      },
      {
        'id': 'donor-unavailable',
        'userId': 'u3',
        'area': 'Bole',
        'bloodType': 'oPositive',
        'latitude': 9.01,
        'longitude': 38.76,
        'isAvailable': false,
        'isVisible': true,
        'updatedAt': '2026-01-10T00:00:00.000Z',
      },
      {
        'id': 'donor-incompatible',
        'userId': 'u4',
        'area': 'Bole',
        'bloodType': 'bPositive',
        'latitude': 9.01,
        'longitude': 38.76,
        'isAvailable': true,
        'isVisible': true,
        'updatedAt': '2026-01-10T00:00:00.000Z',
      },
    ]);

Map<String, dynamic> _requestBody({
  String bloodType = 'oPositive',
  String area = 'Bole',
  double latitude = 9.015,
  double longitude = 38.76,
}) =>
    {
      'request': {
        'id': 'request-1',
        'requesterId': 'user-1',
        'bloodTypeNeeded': bloodType,
        'unitsNeeded': 2,
        'hospital': 'Tikur Anbessa',
        'area': area,
        'latitude': latitude,
        'longitude': longitude,
        'urgency': 'critical',
        'status': 'open',
        'createdAt': '2026-04-01T09:30:00.000Z',
      },
      'limit': 20,
    };

BloodRequest _domainRequest() => BloodRequest(
      id: 'request-1',
      requesterId: 'user-1',
      hospital: 'Tikur Anbessa',
      area: 'Bole',
      bloodTypeNeeded: BloodType.oPositive,
      unitsNeeded: 2,
      latitude: 9.015,
      longitude: 38.76,
      urgency: RequestUrgency.critical,
      status: RequestStatus.open,
      createdAt: DateTime.utc(2026, 4, 1, 9, 30),
    );

void main() {
  group('matching server configuration', () {
    test('honors PORT from the hosting environment and falls back to 8080', () {
      expect(defaultPortFromEnvironment(const {}), 8080);
      expect(defaultPortFromEnvironment(const {'PORT': '10000'}), 10000);
      expect(defaultPortFromEnvironment(const {'PORT': 'not-a-port'}), 8080);
    });
  });

  group('MatchingService', () {
    test('ranks exact, same-area, nearby donors before compatible ones', () {
      final service = MatchingService(donors: _sampleDonors());
      final result = service.matchDonors(_requestBody());
      final matches = result['matches'] as List<Map<String, dynamic>>;

      expect(matches, hasLength(2));
      expect(matches.first['donor']['id'], 'donor-exact');
      expect(matches.first['compatibility'], 'exact');
      expect(matches.first['sameArea'], isTrue);
      expect(matches.first['distanceKm'], isA<double>());
      expect(matches.last['donor']['id'], 'donor-universal');
      expect(matches.last['compatibility'], 'compatible');
      expect(matches.last['sameArea'], isFalse);
      expect(
        (matches.first['rankScore'] as double) >
            (matches.last['rankScore'] as double),
        isTrue,
      );
    });

    test('excludes unavailable, hidden, and incompatible donors', () {
      final service = MatchingService(donors: _sampleDonors());
      final result = service.matchDonors(
        _requestBody(bloodType: 'oNegative'),
      );
      final matches = result['matches'] as List<Map<String, dynamic>>;
      expect(matches.map((m) => (m['donor'] as Map)['id']), ['donor-universal']);
    });

    test('honors limit and rejects invalid payloads', () {
      final service = MatchingService(donors: _sampleDonors());
      final payload = _requestBody();
      payload['limit'] = 1;
      expect((service.matchDonors(payload)['matches'] as List), hasLength(1));

      expect(
        () => service.matchDonors({'request': {'bloodTypeNeeded': 'zz'}}),
        throwsA(isA<MatchingRequestException>()),
      );
      expect(
        () => service.matchDonors({}),
        throwsA(isA<MatchingRequestException>()),
      );
    });
  });

  group('matching server over HTTP', () {
    late HttpServer server;
    late MatchingService service;

    setUp(() async {
      final donorsFile = File('tools/matching_donors.json');
      service = MatchingService(
        donors: MatchingService.parseDonors(
          jsonDecode(await donorsFile.readAsString()),
        ),
      );
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) => handleMatchingRequest(request, service));
    });

    tearDown(() async {
      await server.close(force: true);
    });

    test('GET /health reports readiness', () async {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:${server.port}/health'),
      );
      expect(response.statusCode, 200);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      expect(body['status'], 'ok');
      expect(body['donors'], greaterThan(0));
    });

    test('RestMatchingRepository consumes the live matching service', () async {
      final repository = RestMatchingRepository(
        baseUrl: 'http://127.0.0.1:${server.port}',
        client: http.Client(),
      );
      addTearDown(repository.client.close);

      final donors = await repository.findDonorsFor(_domainRequest());

      expect(donors, isNotEmpty);
      expect(donors.first.bloodType, BloodType.oPositive);
      expect(donors.first.isAvailable, isTrue);
      expect(donors.first.isVisible, isTrue);
      expect(donors.map((d) => d.id), contains('donor-1'));
      expect(donors.map((d) => d.id), isNot(contains('donor-5')));
      expect(donors.map((d) => d.id), isNot(contains('donor-6')));
    });

    test('returns a structured 400 for invalid requests', () async {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:${server.port}/v1/matching/donors'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'request': {'bloodTypeNeeded': 'invalid'}}),
      );
      expect(response.statusCode, 400);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      expect((body['error'] as Map)['code'], 'invalid_request');
    });
  });
}
