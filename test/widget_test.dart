import 'package:dono_here/app.dart';
import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/core/router/app_router.dart';
import 'package:dono_here/core/router/routes.dart';
import 'package:dono_here/data/local/session_store.dart';
import 'package:dono_here/data/repositories/in_memory_auth_repository.dart';
import 'package:dono_here/data/repositories/in_memory_store.dart';
import 'package:dono_here/data/seed/seed_data.dart';
import 'package:dono_here/features/auth/presentation/providers/auth_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderContainer createContainer() {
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

void main() {
  testWidgets('DonoHere app boots into sign in when signed out', (
    tester,
  ) async {
    final container = createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DonoHereApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.text('Need an account? Register'), findsOneWidget);
    expect(find.text('Home (Open Requests)'), findsNothing);
  });

  testWidgets('DonoHere app boots into Home for a signed-in donor', (
    tester,
  ) async {
    final container = createContainer();
    await container
        .read(authProvider.notifier)
        .signIn(email: 'birhanu@example.com', password: 'password123');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DonoHereApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home (Open Requests)'), findsOneWidget);
    expect(find.text('Need an account? Register'), findsNothing);
  });

  testWidgets(
    'redirect guard sends signed-out deep links to sign in, then home after sign in',
    (tester) async {
      final container = createContainer();
      final router = container.read(appRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DonoHereApp(),
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.myRequests);
      await tester.pumpAndSettle();

      expect(find.text('Need an account? Register'), findsOneWidget);
      expect(find.text('My Requests'), findsNothing);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'birhanu@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Home (Open Requests)'), findsOneWidget);
      expect(find.text('Need an account? Register'), findsNothing);
    },
  );
}
