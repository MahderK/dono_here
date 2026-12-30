import 'package:dono_here/core/config/app_config.dart';
import 'package:dono_here/core/utils/enum_labels.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/main.dart' as app;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

const password = 'secret123';

String unique(String prefix) =>
    '$prefix${DateTime.now().microsecondsSinceEpoch}';

/// Starts the app with a fresh ProviderScope, like a restart.
Future<void> launch(WidgetTester tester) async {
  // Never run these tests against the real project.
  expect(AppConfig.useFirebaseEmulator, isTrue);
  await tester.pumpWidget(const SizedBox());
  await app.main();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 150; i++) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
    final list = find.byType(ListView);
    if (list.evaluate().isNotEmpty) {
      await tester.drag(list.last, const Offset(0, -250));
    }
    await tester.pump(const Duration(milliseconds: 300));
  }
  await pumpUntilFound(tester, finder);
  await tester.ensureVisible(finder.last);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(finder.last);
  await tester.pump(const Duration(milliseconds: 800));
}

Future<void> type(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextFormField, label);
  await pumpUntilFound(tester, field);
  await tester.enterText(field, text);
  await tester.pump();
}

/// Signs out any current user and registers a new one. Returns the email.
Future<String> register(WidgetTester tester) async {
  final home = find.text('Home (Open Requests)');
  final needAccount = find.text('Need an account? Register');
  // Wait for the loading spinner to give way to Home or Sign in.
  for (
    var i = 0;
    i < 150 && home.evaluate().isEmpty && needAccount.evaluate().isEmpty;
    i++
  ) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  if (needAccount.evaluate().isEmpty) {
    await pumpUntilFound(tester, home);
    await tap(tester, find.text('Sign Out'));
  }
  await tap(tester, needAccount);
  final email = '${unique('user')}@test.com';
  await type(tester, 'Full Name', 'Test User');
  await type(tester, 'Phone Number', '0911000000');
  await type(tester, 'Email', email);
  await type(tester, 'Password', password);
  await tap(tester, find.text('Create Account'));
  await pumpUntilFound(tester, home);
  return email;
}

Future<void> saveProfile(WidgetTester tester) async {
  await tap(tester, find.text('Donor Profile'));
  await tap(tester, find.text('Blood type'));
  await tap(tester, find.text(BloodType.oPositive.label));
  await tap(tester, find.text('Area'));
  await tap(tester, find.text('Bole'));
  await tap(tester, find.text('Save profile'));
  await pumpUntilFound(tester, find.text('Profile saved'));
}

Future<String> postRequest(WidgetTester tester) async {
  final hospital = unique('Hospital ');
  await tap(tester, find.text('Create Request'));
  await tap(tester, find.text('Blood type needed'));
  await tap(tester, find.text(BloodType.oPositive.label));
  await type(tester, 'Units needed', '2');
  await type(tester, 'Hospital', hospital);
  await type(tester, 'Area / city (used for nearby matching)', 'Bole');
  await tap(tester, find.text('Submit request'));
  await pumpUntilFound(tester, find.text('Blood request posted'));
  return hospital;
}

Future<void> openMyRequest(WidgetTester tester, String hospital) async {
  await tap(tester, find.text('My Requests'));
  await tap(tester, find.text(hospital));
  await pumpUntilFound(tester, find.text('Request Detail'));
}

/// Wipes the emulators so every test cleans up after itself.
Future<void> clearEmulators() async {
  final project = Firebase.app().options.projectId;
  const host = AppConfig.firebaseEmulatorHost;
  await expectCleared(
    Uri.parse(
      'http://$host:${AppConfig.firebaseFirestoreEmulatorPort}'
      '/emulator/v1/projects/$project/databases/(default)/documents',
    ),
  );
  await expectCleared(
    Uri.parse(
      'http://$host:${AppConfig.firebaseAuthEmulatorPort}'
      '/emulator/v1/projects/$project/accounts',
    ),
  );
}

Future<void> expectCleared(Uri url) async {
  final response = await http.delete(url);
  expect(response.statusCode, anyOf(200, 204), reason: 'Wipe failed: $url');
}
