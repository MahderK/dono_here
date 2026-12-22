import 'dart:convert';
import 'dart:io';

import 'package:dono_here/data/matching_api/donor_match_dto.dart';
import 'package:dono_here/data/matching_api/matching_api_exception.dart';
import 'package:dono_here/data/matching_api/matching_api_mapper.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mapper = MatchingApiMapper();

  group('matching API contract', () {
    test('parses realistic success fixture and maps to domain', () async {
      final file = File('test/fixtures/matching_donors_success.json');
      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;

      final response = MatchingDonorsResponseDto.fromJson(json);
      final match = mapper.toDomain(response.matches.single);
      final profile = mapper.toDonorProfile(response.matches.single.donor);

      expect(response.matches, hasLength(1));
      expect(profile.id, 'donor-1');
      expect(profile.bloodType, BloodType.oPositive);
      expect(profile.area, 'Bole');
      expect(match.profile.id, 'donor-1');
      expect(match.distanceKm, 1.2);
      expect(match.sameArea, isTrue);
      expect(match.compatibility, 'exact');
      expect(match.rankScore, 0.98);
    });

    test('throws typed bad-response error for malformed payload', () {
      expect(
        () => DonorMatchDto.fromJson(const {
          'donor': {'id': 'donor-1'},
        }),
        throwsA(isA<MatchingApiBadResponseException>()),
      );
    });

    test('throws typed bad-response error for unknown enum value', () {
      final dto = DonorProfileDto.fromJson(const {
        'id': 'donor-1',
        'userId': 'user-2',
        'bloodType': 'O+',
        'area': 'Bole',
        'latitude': 9.01,
        'longitude': 38.76,
        'isAvailable': true,
        'isVisible': true,
        'lastDonation': null,
        'updatedAt': '2026-04-01T10:00:00.000Z',
      });

      expect(
        () => mapper.toDonorProfile(dto),
        throwsA(isA<MatchingApiBadResponseException>()),
      );
    });

    test('exposes short user-facing messages', () {
      expect(
        const MatchingApiTimeoutException().userMessage,
        'Finding donors is taking too long. Please try again.',
      );
      expect(
        const MatchingApiBadResponseException('bad').userMessage,
        'Received an unexpected response from the matching service.',
      );
      expect(
        const MatchingApiHttpException(statusCode: 500).userMessage,
        'Matching service is unavailable right now. Please try again.',
      );
    });
  });
}
