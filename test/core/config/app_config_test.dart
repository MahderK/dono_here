import 'package:dono_here/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matching API base URL is configured', () {
    if (AppConfig.flavour == 'production' &&
        const String.fromEnvironment('MATCHING_API_BASE_URL').isEmpty) {
      expect(() => AppConfig.matchingApiBaseUrl, throwsStateError);
      return;
    }
    final uri = Uri.tryParse(AppConfig.matchingApiBaseUrl);

    expect(AppConfig.matchingApiBaseUrl, isNotEmpty);
    expect(uri, isNotNull);
    expect(uri!.hasScheme, isTrue);
    expect(uri.host, isNotEmpty);
  });

  test('emulator configuration', () {
    if (AppConfig.useFirebaseEmulator) {
      expect(AppConfig.firebaseEmulatorHost, '10.0.2.2');
      expect(AppConfig.firebaseAuthEmulatorPort, 9099);
      expect(AppConfig.firebaseFirestoreEmulatorPort, 8080);
      expect(AppConfig.matchingApiBaseUrl, 'http://10.0.2.2:8081');
    } else {
      expect(AppConfig.flavour, 'production');
    }
  });

  group('flavour endpoint separation', () {
    test('development uses Firebase emulators and local REST on 8081', () {
      expect(
        AppConfig.resolveUseFirebaseEmulator(flavour: 'development'),
        isTrue,
      );
      expect(
        AppConfig.resolveMatchingApiBaseUrl(
          flavour: 'development',
          useFirebaseEmulator: true,
        ),
        'http://10.0.2.2:8081',
      );
      expect(
        AppConfig.resolveMatchingApiBaseUrl(
          flavour: 'development',
          useFirebaseEmulator: true,
          emulatorHost: '192.168.1.6',
        ),
        'http://192.168.1.6:8081',
      );
    });

    test('production uses real Firebase and requires an explicit REST URL', () {
      expect(
        AppConfig.resolveUseFirebaseEmulator(flavour: 'production'),
        isFalse,
      );
      expect(
        AppConfig.resolveUseFirebaseEmulator(
          flavour: 'production',
          override: true,
        ),
        isTrue,
      );
      expect(
        () => AppConfig.resolveMatchingApiBaseUrl(
          flavour: 'production',
          useFirebaseEmulator: false,
        ),
        throwsStateError,
      );
      expect(
        AppConfig.resolveMatchingApiBaseUrl(
          flavour: 'production',
          useFirebaseEmulator: false,
          override: 'https://matching.donohere.example.com',
        ),
        'https://matching.donohere.example.com',
      );
    });

    test('MATCHING_API_BASE_URL override wins for both flavours', () {
      for (final flavour in ['development', 'production']) {
        expect(
          AppConfig.resolveMatchingApiBaseUrl(
            flavour: flavour,
            useFirebaseEmulator: flavour == 'development',
            override: 'http://10.0.2.2:8080',
          ),
          'http://10.0.2.2:8080',
        );
      }
    });
  });
}
