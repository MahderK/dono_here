import 'dart:convert';
import 'dart:io';

import 'matching_service.dart';

/// Local REST matching service for DonoHere.
///
/// Run with:
/// ```bash
/// dart run tools/matching_server.dart --port 8080
/// ```
/// Dates and donor records live in `tools/matching_donors.json`, so the service
/// can be started with no external database or credential setup.
/// Default port: `PORT` from the hosting platform (Cloud Run, Render, etc.),
/// falling back to 8080 for local development.
int defaultPortFromEnvironment(Map<String, String> environment) =>
    int.tryParse(environment['PORT'] ?? '') ?? 8080;

Future<void> main(List<String> arguments) async {
  var host = '0.0.0.0';
  var port = defaultPortFromEnvironment(Platform.environment);
  var donorsPath = 'tools/matching_donors.json';

  for (var i = 0; i < arguments.length; i++) {
    final arg = arguments[i];
    if (arg == '--host' && i + 1 < arguments.length) {
      host = arguments[++i];
    } else if (arg == '--port' && i + 1 < arguments.length) {
      port = int.tryParse(arguments[++i]) ?? 0;
    } else if (arg == '--donors' && i + 1 < arguments.length) {
      donorsPath = arguments[++i];
    } else if (arg == '--help' || arg == '-h') {
      stdout.writeln(
        'Usage: dart run tools/matching_server.dart '
        '[--host 0.0.0.0] [--port 8080] [--donors tools/matching_donors.json]',
      );
      return;
    } else {
      stderr.writeln('Unknown argument: $arg (use --help)');
      exitCode = 64;
      return;
    }
  }

  if (port < 1 || port > 65535) {
    stderr.writeln('Port must be between 1 and 65535');
    exitCode = 64;
    return;
  }

  final donorsFile = File(donorsPath);
  if (!donorsFile.existsSync()) {
    stderr.writeln('Donor data file not found: $donorsPath');
    exitCode = 66;
    return;
  }

  final MatchingService service;
  try {
    final decoded = jsonDecode(await donorsFile.readAsString());
    service = MatchingService(donors: MatchingService.parseDonors(decoded));
  } on FormatException catch (error) {
    stderr.writeln('Invalid donor data in $donorsPath: ${error.message}');
    exitCode = 78;
    return;
  }

  final server = await HttpServer.bind(host, port);
  stdout.writeln(
    'DonoHere matching service listening on '
    'http://${host == '0.0.0.0' ? 'localhost' : host}:${server.port} '
    '(${service.health()['donors']} donors)',
  );
  await for (final request in server) {
    await handleMatchingRequest(request, service);
  }
}

/// Handles one HTTP request for [service]; exposed so tests can bind an
/// `HttpServer` on an ephemeral port and exercise the real client over HTTP.
Future<void> handleMatchingRequest(
  HttpRequest request,
  MatchingService service,
) async {
  request.response.headers
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
    ..set('Access-Control-Allow-Headers', 'Content-Type, Accept');

  try {
    if (request.method == 'OPTIONS') {
      request.response.statusCode = 204;
      await request.response.close();
      return;
    }
    if (request.method == 'GET' && request.uri.path == '/health') {
      await _writeJson(request.response, 200, service.health());
      return;
    }
    if (request.method == 'POST' && request.uri.path == '/v1/matching/donors') {
      final body = await utf8.decoder.bind(request).join();
      final Object? decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        throw const MatchingRequestException('Malformed JSON body');
      }
      await _writeJson(request.response, 200, service.matchDonors(decoded));
      return;
    }
    await _writeJson(request.response, 404, {
      'error': {
        'code': 'not_found',
        'message': 'Endpoint not found',
      },
    });
  } on MatchingRequestException catch (error) {
    await _writeJson(request.response, 400, {
      'error': {
        'code': 'invalid_request',
        'message': error.message,
      },
    });
  } catch (error) {
    stderr.writeln('Matching service error: $error');
    await _writeJson(request.response, 500, {
      'error': {
        'code': 'server_error',
        'message': 'Internal matching error',
      },
    });
  }
}

Future<void> _writeJson(
  HttpResponse response,
  int statusCode,
  Object? body,
) async {
  response.statusCode = statusCode;
  response.headers.contentType = ContentType.json;
  response.write(jsonEncode(body));
  await response.close();
}
