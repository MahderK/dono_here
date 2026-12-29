import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../domain/models/blood_request.dart';
import '../../domain/models/donor_profile.dart';
import '../../domain/repositories/matching_repository.dart';
import '../matching_api/donor_match_dto.dart';
import '../matching_api/matching_api_exception.dart';
import '../matching_api/matching_api_mapper.dart';
import '../matching_api/matching_donors_request_dto.dart';

/// REST-backed matching data source implementing the #28 contract.
///
/// The HTTP client is injected so tests can supply a fake/mock client; only
/// typed [MatchingApiException] subclasses escape this repository.
class RestMatchingRepository implements MatchingRepository {
  RestMatchingRepository({
    required this.client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 10),
    this.mapper = const MatchingApiMapper(),
  }) : baseUrl = baseUrl ?? AppConfig.matchingApiBaseUrl;

  final http.Client client;
  final String baseUrl;
  final Duration timeout;
  final MatchingApiMapper mapper;

  @override
  Future<List<DonorProfile>> findDonorsFor(BloodRequest request) async {
    final uri = _matchingUri();
    final body = jsonEncode(
      MatchingDonorsRequestDto.fromBloodRequest(request).toJson(),
    );

    final http.Response response;
    try {
      response = await client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: body,
          )
          .timeout(timeout);
    } on TimeoutException catch (error) {
      throw MatchingApiTimeoutException(cause: error);
    } on SocketException catch (error) {
      throw MatchingApiNetworkException(cause: error);
    } on IOException catch (error) {
      throw MatchingApiNetworkException(cause: error);
    } on http.ClientException catch (error) {
      throw MatchingApiNetworkException(cause: error);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MatchingApiHttpException(
        statusCode: response.statusCode,
        serverMessage: _serverMessage(response.body),
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      throw MatchingApiBadResponseException(
        'Malformed JSON from matching service',
        cause: error,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const MatchingApiBadResponseException(
        'Expected a JSON object from matching service',
      );
    }

    final dto = MatchingDonorsResponseDto.fromJson(decoded);
    return dto.matches.map((match) => mapper.toDomain(match).profile).toList();
  }

  Uri _matchingUri() {
    try {
      final base = Uri.parse(baseUrl);
      if (!base.hasScheme || base.host.isEmpty) {
        throw FormatException('Invalid matching API base URL: $baseUrl');
      }
      final basePath = base.path.replaceFirst(RegExp(r'/+$'), '');
      return base.replace(path: '$basePath/v1/matching/donors');
    } on FormatException catch (error) {
      throw MatchingApiNetworkException(cause: error);
    }
  }

  String? _serverMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is Map<String, dynamic>) {
          final message = error['message'];
          if (message is String && message.trim().isNotEmpty) {
            return message.trim();
          }
        }
      }
    } catch (_) {
      // Error bodies are not required to be JSON.
    }
    return null;
  }
}
