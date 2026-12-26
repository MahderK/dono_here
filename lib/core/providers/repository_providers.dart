import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/local/session_store.dart';
import '../../data/repositories/cached_blood_request_repository.dart';
import '../../data/repositories/cached_donor_repository.dart';
import '../../data/repositories/in_memory_auth_repository.dart';
import '../../data/repositories/in_memory_blood_request_repository.dart';
import '../../data/repositories/in_memory_donor_repository.dart';
import '../../data/repositories/in_memory_request_response_repository.dart';
import '../../data/repositories/in_memory_store.dart';
import '../../data/repositories/in_memory_user_repository.dart';
import '../../data/repositories/rest_matching_repository.dart';
import '../../data/seed/seed_data.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/blood_request_repository.dart';
import '../../domain/repositories/donor_repository.dart';
import '../../domain/repositories/matching_repository.dart';
import '../../domain/repositories/request_response_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../config/app_config.dart';
import 'local_storage_providers.dart';

final seedDataProvider = Provider<SeedData>((ref) => SeedData.sample());

final inMemoryStoreProvider = Provider<InMemoryStore>((ref) {
  final seed = ref.watch(seedDataProvider);
  return InMemoryStore(
    users: seed.users,
    donorProfiles: seed.donorProfiles,
    bloodRequests: seed.bloodRequests,
    responses: seed.responses,
  );
});

/// Session persistence (shared_preferences in production, in-memory in tests).
final sessionStoreProvider = Provider<SessionStore>((ref) {
  return InMemorySessionStore();
});

final firebaseAuthProvider = Provider<fb.FirebaseAuth>(
  (ref) => fb.FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

/// Defaults to the in-memory implementation so tests don't touch Firebase.
/// `main.dart` overrides this with [FirebaseAuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return InMemoryAuthRepository(
    ref.watch(inMemoryStoreProvider),
    sessionStore: ref.watch(sessionStoreProvider),
  );
});

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => InMemoryUserRepository(ref.watch(inMemoryStoreProvider)),
);

/// Remote donor source; `main.dart` overrides this with Firestore.
final donorRemoteProvider = Provider<DonorRepository>(
  (ref) => InMemoryDonorRepository(ref.watch(inMemoryStoreProvider)),
);

/// Remote blood-request source; `main.dart` overrides this with Firestore.
final bloodRequestRemoteProvider = Provider<BloodRequestRepository>(
  (ref) => InMemoryBloodRequestRepository(ref.watch(inMemoryStoreProvider)),
);

/// Exposes the remote wrapped in the Drift read-through cache whenever
/// [activeLocalCacheProvider] is set (as it is in `main.dart`).
final donorRepositoryProvider = Provider<DonorRepository>((ref) {
  final remote = ref.watch(donorRemoteProvider);
  final cache = ref.watch(activeLocalCacheProvider);
  if (cache == null) return remote;
  return CachedDonorRepository(
    remote: remote,
    cache: cache,
    onStatusChanged: ref.read(donorCacheStatusProvider.notifier).update,
  );
});

final bloodRequestRepositoryProvider = Provider<BloodRequestRepository>((ref) {
  final remote = ref.watch(bloodRequestRemoteProvider);
  final cache = ref.watch(activeLocalCacheProvider);
  if (cache == null) return remote;
  return CachedBloodRequestRepository(
    remote: remote,
    cache: cache,
    onStatusChanged: ref.read(bloodRequestCacheStatusProvider.notifier).update,
  );
});

/// Injectable HTTP client for the REST matching service.
///
/// Tests override this with `MockClient` (from `package:http/testing.dart`).
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final matchingApiBaseUrlProvider = Provider<String>(
  (ref) => AppConfig.matchingApiBaseUrl,
);

final matchingRepositoryProvider = Provider<MatchingRepository>((ref) {
  return RestMatchingRepository(
    client: ref.watch(httpClientProvider),
    baseUrl: ref.watch(matchingApiBaseUrlProvider),
  );
});

/// Defaults to an in-memory implementation so tests don't touch Firebase.
/// `main.dart` overrides this with [FirestoreRequestResponseRepository] via
/// `firestoreRequestOverrides`.
final requestResponseRepositoryProvider = Provider<RequestResponseRepository>(
  (ref) => InMemoryRequestResponseRepository(ref.watch(inMemoryStoreProvider)),
);
