/// Build-time application configuration.
///
/// The active flavour comes from `--dart-define=FLAVOUR=...`, falling back to
/// Flutter's automatic `--flavor` define (`FLUTTER_APP_FLAVOR`) and finally to
/// `development`. `MATCHING_API_BASE_URL` always takes precedence.
abstract final class AppConfig {
  static const String flavour = String.fromEnvironment(
    'FLAVOUR',
    defaultValue: String.fromEnvironment(
      'FLUTTER_APP_FLAVOR',
      defaultValue: 'development',
    ),
  );

  static const bool _emulatorOverride =
      String.fromEnvironment('USE_FIREBASE_EMULATOR') == 'true';

  static const String firebaseEmulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  static int get firebaseAuthEmulatorPort =>
      int.tryParse(
        const String.fromEnvironment(
          'FIREBASE_AUTH_EMULATOR_PORT',
          defaultValue: '9099',
        ),
      ) ??
      9099;

  static int get firebaseFirestoreEmulatorPort =>
      int.tryParse(
        const String.fromEnvironment(
          'FIREBASE_FIRESTORE_EMULATOR_PORT',
          defaultValue: '8080',
        ),
      ) ??
      8080;

  static const String _matchingApiBaseUrlOverride = String.fromEnvironment(
    'MATCHING_API_BASE_URL',
  );

  static bool get useFirebaseEmulator => resolveUseFirebaseEmulator(
    flavour: flavour,
    override: _emulatorOverride,
  );

  static bool resolveUseFirebaseEmulator({
    required String flavour,
    bool override = false,
  }) =>
      flavour == 'development' || override;

  static String get matchingApiBaseUrl => resolveMatchingApiBaseUrl(
    flavour: flavour,
    useFirebaseEmulator: useFirebaseEmulator,
    emulatorHost: firebaseEmulatorHost,
    override: _matchingApiBaseUrlOverride,
  );

  /// Resolves the REST matching base URL without relying on compile-time
  /// environment variables, so both flavours can be asserted in one test run.
  static String resolveMatchingApiBaseUrl({
    required String flavour,
    required bool useFirebaseEmulator,
    String emulatorHost = '10.0.2.2',
    String override = '',
  }) {
    if (override.isNotEmpty) {
      return override;
    }
    if (useFirebaseEmulator || flavour == 'development') {
      // With the Firestore emulator on 8080, the bundled REST service uses 8081.
      // The host follows FIREBASE_EMULATOR_HOST so iOS simulator / desktop / LAN
      // builds don't point at the Android-emulator loopback by accident.
      return 'http://$emulatorHost:8081';
    }
    // Fail closed: a production build must never silently fall back to a
    // local emulator address.
    throw StateError(
      'MATCHING_API_BASE_URL must be supplied for the production flavour '
      '(--dart-define=MATCHING_API_BASE_URL=https://<deployed-service>).',
    );
  }
}
