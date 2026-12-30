import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/providers/firestore_request_overrides.dart';
import 'core/providers/local_storage_providers.dart';
import 'core/providers/repository_providers.dart';
import 'data/local/app_database.dart';
import 'data/local/drift_local_cache_service.dart';
import 'data/firestore/firebase_firestore_adapter.dart';
import 'data/firestore/firestore_donor_repository.dart';
import 'data/firestore/firestore_user_repository.dart';
import 'data/local/shared_preferences_session_store.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'firebase_options.dart';

/// Created once, so calling main() again (integration tests) reuses it.
AppDatabase? _database;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final firstLaunch = _database == null;
  final database = _database ??= AppDatabase();
  final cacheService = DriftLocalCacheService(database);
  // Keeps a copy of loaded data on the phone, so it is there after a restart
  // and without a connection.
  if (!firstLaunch) {
    // Firebase settings can only be set once.
  } else if (AppConfig.useFirebaseEmulator) {
    await fb.FirebaseAuth.instance.useAuthEmulator(
      AppConfig.firebaseEmulatorHost,
      AppConfig.firebaseAuthEmulatorPort,
    );
    FirebaseFirestore.instance.settings = Settings(
      persistenceEnabled: true,
      host:
          '${AppConfig.firebaseEmulatorHost}:'
          '${AppConfig.firebaseFirestoreEmulatorPort}',
      sslEnabled: false,
    );
  } else {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  }
  final sessionStore = await SharedPreferencesSessionStore.create();
  final firestore = FirebaseFirestoreAdapter(FirebaseFirestore.instance);

  runApp(
    ProviderScope(
      overrides: [
        ...firestoreRequestOverrides(firestore),
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(database),
        activeLocalCacheProvider.overrideWithValue(cacheService),
        sessionStoreProvider.overrideWithValue(sessionStore),
        authRepositoryProvider.overrideWith((ref) {
          return FirebaseAuthRepository(
            firebaseAuth: fb.FirebaseAuth.instance,
            firestore: FirebaseFirestore.instance,
            sessionStore: ref.watch(sessionStoreProvider),
          );
        }),
        // Override the remote, not the cached repository, so the Drift cache
        // decorators above stay active in the running app.
        donorRemoteProvider.overrideWithValue(
          FirestoreDonorRepository(firestore),
        ),
        userRepositoryProvider.overrideWithValue(
          FirestoreUserRepository(firestore),
        ),
      ],
      child: const DonoHereApp(),
    ),
  );
}
