/// Build-time application configuration.
///
/// Override the matching service URL when running or building:
/// `flutter run --dart-define=MATCHING_API_BASE_URL=https://example.com`
abstract final class AppConfig {
  static const String matchingApiBaseUrl = String.fromEnvironment(
    'MATCHING_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );
}
