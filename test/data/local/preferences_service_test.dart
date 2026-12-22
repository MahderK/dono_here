import 'package:dono_here/data/local/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('persists session flags and locale across service instances', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = SharedPreferencesService(prefs);

    expect(service.isSignedIn, isFalse);
    expect(service.currentUserId, isNull);
    expect(service.preferredLocale, isNull);

    await service.setSignedIn(true);
    await service.setCurrentUserId('user-42');
    await service.setPreferredLocale('en');

    // Simulate a restart reading from the same backing store.
    final reopened = SharedPreferencesService(
      await SharedPreferences.getInstance(),
    );
    expect(reopened.isSignedIn, isTrue);
    expect(reopened.currentUserId, 'user-42');
    expect(reopened.preferredLocale, 'en');

    await reopened.clearSession();
    expect(reopened.isSignedIn, isFalse);
    expect(reopened.currentUserId, isNull);
    expect(reopened.preferredLocale, 'en');
  });
}
