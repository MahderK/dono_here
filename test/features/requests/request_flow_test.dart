import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/data/local/session_store.dart';
import 'package:dono_here/data/repositories/in_memory_auth_repository.dart';
import 'package:dono_here/data/repositories/in_memory_store.dart';
import 'package:dono_here/data/seed/seed_data.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/features/auth/presentation/providers/auth_provider.dart';
import 'package:dono_here/features/requests/presentation/home_screen.dart';
import 'package:dono_here/features/requests/presentation/providers/requests_providers.dart';
import 'package:dono_here/features/requests/presentation/request_detail_screen.dart';

ProviderContainer _containerFor() {
  final container = ProviderContainer(
    overrides: [
      inMemoryStoreProvider.overrideWithValue(
        InMemoryStore.fromSeed(SeedData.sample()),
      ),
      sessionStoreProvider.overrideWithValue(InMemorySessionStore()),
      authRepositoryProvider.overrideWith(
        (ref) => InMemoryAuthRepository(
          ref.watch(inMemoryStoreProvider),
          sessionStore: ref.watch(sessionStoreProvider),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<ProviderContainer> _signedInContainer(String email) async {
  final container = _containerFor();
  await container.read(authProvider.notifier).signIn(
        email: email,
        password: 'password123',
      );
  return container;
}

Widget _scoped(ProviderContainer container, Widget child) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(home: child),
  );
}

void main() {
  test('fulfilling a request removes it from the open requests', () async {
    final container = await _signedInContainer('ada@example.com');

    final before = await container.read(openRequestsProvider.future);
    expect(before.map((r) => r.id), contains('request-1'));

    await container
        .read(myRequestsProvider.notifier)
        .fulfillRequest('request-1');

    final open = await container.read(openRequestsProvider.future);
    expect(open.map((r) => r.id), isNot(contains('request-1')));

    final mine = await container.read(myRequestsProvider.future);
    expect(
      mine.firstWhere((r) => r.id == 'request-1').status,
      RequestStatus.fulfilled,
    );
  });

  test('only the requester can mark a request fulfilled', () async {
    final container = await _signedInContainer('birhanu@example.com');

    await expectLater(
      container.read(myRequestsProvider.notifier).fulfillRequest('request-1'),
      throwsA(isA<StateError>()),
    );
  });

  test('a newly created request shows up in the open requests', () async {
    final container = await _signedInContainer('ada@example.com');

    await container.read(openRequestsProvider.future);
    final created = await container
        .read(myRequestsProvider.notifier)
        .createRequest(
          bloodType: BloodType.aNegative,
          units: 1,
          hospital: 'Black Lion',
          area: 'Bole',
          urgency: RequestUrgency.low,
        );

    final open = await container.read(openRequestsProvider.future);
    expect(open.map((r) => r.id), contains(created.id));
  });

  testWidgets('Home lists open requests that match the donor blood type', (
    tester,
  ) async {
    final container = await _signedInContainer('birhanu@example.com');

    await tester.pumpWidget(_scoped(container, const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Tikur Anbessa'), findsOneWidget);
  });

  testWidgets('detail shows the request and the requester can fulfil it', (
    tester,
  ) async {
    final container = await _signedInContainer('ada@example.com');
    await tester.pumpWidget(
      _scoped(container, const RequestDetailScreen(requestId: 'request-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tikur Anbessa'), findsOneWidget);
    final fulfil = find.text('Mark as fulfilled');
    expect(fulfil, findsOneWidget);

    await tester.ensureVisible(fulfil);
    await tester.tap(fulfil);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Mark as fulfilled'), findsNothing);
    expect(find.text('Fulfilled'), findsWidgets);
  });

  testWidgets('detail hides the fulfil button from other users', (
    tester,
  ) async {
    final container = await _signedInContainer('birhanu@example.com');
    await tester.pumpWidget(
      _scoped(container, const RequestDetailScreen(requestId: 'request-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tikur Anbessa'), findsOneWidget);
    expect(find.text('Mark as fulfilled'), findsNothing);
  });

  testWidgets('detail shows a not-found message for an unknown id', (
    tester,
  ) async {
    final container = await _signedInContainer('ada@example.com');
    await tester.pumpWidget(
      _scoped(container, const RequestDetailScreen(requestId: 'nope')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Request not found'), findsOneWidget);
  });

  testWidgets('Home asks a user without a donor profile to complete it', (
    tester,
  ) async {
    // Default user-1 has no donor profile.
    final container = await _signedInContainer('ada@example.com');
    await tester.pumpWidget(_scoped(container, const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Complete profile'), findsOneWidget);
    expect(find.text('Tikur Anbessa'), findsNothing);
  });

  testWidgets('a matching donor can respond to a request', (tester) async {
    final container = await _signedInContainer('birhanu@example.com');
    await tester.pumpWidget(
      _scoped(container, const RequestDetailScreen(requestId: 'request-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mark as fulfilled'), findsNothing);
    final respond = find.text('Respond');
    expect(respond, findsOneWidget);

    await tester.ensureVisible(respond);
    await tester.tap(respond);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('You already responded to this request.'), findsOneWidget);
  });
}
