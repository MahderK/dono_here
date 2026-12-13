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
}
