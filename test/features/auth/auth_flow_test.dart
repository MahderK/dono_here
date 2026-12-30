import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/data/local/session_store.dart';
import 'package:dono_here/data/repositories/in_memory_auth_repository.dart';
import 'package:dono_here/data/repositories/in_memory_store.dart';
import 'package:dono_here/data/seed/seed_data.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const demoPassword = 'password123';

  ProviderContainer createContainer({SessionStore? sessionStore}) {
    final store = InMemoryStore.fromSeed(SeedData.sample());
    final container = ProviderContainer(
      overrides: [
        inMemoryStoreProvider.overrideWithValue(store),
        sessionStoreProvider.overrideWithValue(
          sessionStore ?? InMemorySessionStore(),
        ),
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

  test('signIn sets the authenticated user from the repository', () async {
    final container = createContainer();

    await container
        .read(authProvider.notifier)
        .signIn(email: 'birhanu@example.com', password: demoPassword);

    final state = container.read(authProvider);
    expect(state.user?.id, 'user-2');
    expect(state.user?.email, 'birhanu@example.com');
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, isNull);
  });

  test('signIn rejects a wrong password', () async {
    final container = createContainer();

    await container
        .read(authProvider.notifier)
        .signIn(email: 'birhanu@example.com', password: 'wrong-password');

    final state = container.read(authProvider);
    expect(state.user, isNull);
    expect(state.errorMessage, contains('Incorrect'));
  });

  test('register creates a user and signs them in', () async {
    final container = createContainer();

    await container
        .read(authProvider.notifier)
        .register(
          fullName: 'Test Donor',
          email: 'new.donor@example.com',
          phoneNumber: '0911000000',
          role: 'donor',
          password: demoPassword,
        );

    final state = container.read(authProvider);
    expect(state.user?.email, 'new.donor@example.com');
    expect(state.user?.role, UserRole.donor);
    expect(state.errorMessage, isNull);
  });

  test('signOut clears the authenticated user', () async {
    final container = createContainer();

    await container
        .read(authProvider.notifier)
        .signIn(email: 'birhanu@example.com', password: demoPassword);
    await container.read(authProvider.notifier).signOut();

    expect(container.read(authProvider).user, isNull);
  });

  test(
    'session persists across container restart (simulated app restart)',
    () async {
      final sessionStore = InMemorySessionStore();

      final first = createContainer(sessionStore: sessionStore);
      await first
          .read(authProvider.notifier)
          .signIn(email: 'birhanu@example.com', password: demoPassword);
      expect(first.read(authProvider).user?.id, 'user-2');

      // Simulate app restart: new container, same session store + same repo store.
      final secondStore = InMemoryStore.fromSeed(SeedData.sample());
      final second = ProviderContainer(
        overrides: [
          inMemoryStoreProvider.overrideWithValue(secondStore),
          sessionStoreProvider.overrideWithValue(sessionStore),
          authRepositoryProvider.overrideWith(
            (ref) => InMemoryAuthRepository(
              ref.watch(inMemoryStoreProvider),
              sessionStore: ref.watch(sessionStoreProvider),
            ),
          ),
        ],
      );
      addTearDown(second.dispose);
      final subscription = second.listen(authProvider, (previous, next) {});
      addTearDown(subscription.close);

      // Allow restore microtask to run.
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(second.read(authProvider).isInitialized, isTrue);
      expect(second.read(authProvider).user?.id, 'user-2');
    },
  );

  test(
    'signOut clears persisted session so restart stays signed out',
    () async {
      final sessionStore = InMemorySessionStore();

      final first = createContainer(sessionStore: sessionStore);
      await first
          .read(authProvider.notifier)
          .signIn(email: 'birhanu@example.com', password: demoPassword);
      await first.read(authProvider.notifier).signOut();

      final secondStore = InMemoryStore.fromSeed(SeedData.sample());
      final second = ProviderContainer(
        overrides: [
          inMemoryStoreProvider.overrideWithValue(secondStore),
          sessionStoreProvider.overrideWithValue(sessionStore),
          authRepositoryProvider.overrideWith(
            (ref) => InMemoryAuthRepository(
              ref.watch(inMemoryStoreProvider),
              sessionStore: ref.watch(sessionStoreProvider),
            ),
          ),
        ],
      );
      addTearDown(second.dispose);
      final subscription = second.listen(authProvider, (previous, next) {});
      addTearDown(subscription.close);

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(second.read(authProvider).isInitialized, isTrue);
      expect(second.read(authProvider).user, isNull);
    },
  );
}
