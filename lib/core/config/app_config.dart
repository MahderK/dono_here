/// Build-time application configuration.
abstract final class AppConfig {
  static const bool useFirebaseEmulator =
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

  static String get matchingApiBaseUrl {
    if (_matchingApiBaseUrlOverride.isNotEmpty) {
      return _matchingApiBaseUrlOverride;
    }
    // With the Firestore emulator on 8080, the bundled REST service uses 8081.
    // The host follows FIREBASE_EMULATOR_HOST so iOS simulator / desktop / LAN
    // builds don't point at the Android-emulator loopback by accident.
    if (useFirebaseEmulator) {
      return 'http://$firebaseEmulatorHost:8081';
    }
    return 'http://10.0.2.2:8080';
  }
}
