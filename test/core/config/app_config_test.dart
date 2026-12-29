import 'package:dono_here/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matching API base URL is configured', () {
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
      expect(AppConfig.matchingApiBaseUrl, 'http://10.0.2.2:8080');
    }
  });
}
