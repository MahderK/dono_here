import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

const restDown = bool.fromEnvironment('EXPECT_REST_DOWN');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  tearDown(clearEmulators);

  testWidgets('story 1: register and stay signed in', (tester) async {
    await launch(tester);
    await register(tester);
    await launch(tester);
    await pumpUntilFound(tester, find.text('Home (Open Requests)'));
  }, skip: restDown);

  testWidgets('story 2: donor profile survives restart', (tester) async {
    await launch(tester);
    await register(tester);
    await saveProfile(tester);
    await launch(tester);
    await tap(tester, find.text('Donor Profile'));
    await pumpUntilFound(tester, find.text('Bole'));
  }, skip: restDown);

  testWidgets('story 3: posted request is in My Requests', (tester) async {
    await launch(tester);
    await register(tester);
    final hospital = await postRequest(tester);
    await tap(tester, find.text('My Requests'));
    await pumpUntilFound(tester, find.text(hospital));
  }, skip: restDown);

  testWidgets('stories 4 and 7: nearby donors from REST', (tester) async {
    await launch(tester);
    await register(tester);
    await openMyRequest(tester, await postRequest(tester));
    await tap(tester, find.text('View Nearby Donors'));
    await pumpUntilFound(tester, find.text('Same area'));
  }, skip: restDown);

  testWidgets('story 7: error when REST is unavailable', (tester) async {
    await launch(tester);
    await register(tester);
    await openMyRequest(tester, await postRequest(tester));
    await tap(tester, find.text('View Nearby Donors'));
    await pumpUntilFound(tester, find.text('Retry'));
  }, skip: !restDown);

  testWidgets('stories 5 and 6: see and respond', (tester) async {
    await launch(tester);
    await register(tester);
    final hospital = await postRequest(tester);
    await tap(tester, find.text('Home'));
    await register(tester);
    await saveProfile(tester);
    await tap(tester, find.text('Home'));
    await tap(tester, find.text(hospital));
    await tap(tester, find.text('Respond'));
    await launch(tester);
    await pumpUntilFound(tester, find.text('Responded'));
  }, skip: restDown);

  testWidgets('story 8: mark request fulfilled', (tester) async {
    await launch(tester);
    await register(tester);
    await openMyRequest(tester, await postRequest(tester));
    await tap(tester, find.text('Mark as fulfilled'));
    await pumpUntilFound(tester, find.text('Request marked as fulfilled'));
  }, skip: restDown);
}
