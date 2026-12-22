import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/local_storage_providers.dart';
import 'core/providers/repository_providers.dart';
import 'data/local/app_database.dart';
import 'data/local/drift_local_cache_service.dart';
import 'data/local/shared_preferences_session_store.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final database = AppDatabase();
  final cacheService = DriftLocalCacheService(database);
  final sessionStore = await SharedPreferencesSessionStore.create();

  runApp(
    ProviderScope(
      overrides: [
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
      ],
      child: const DonoHereApp(),
    ),
  );
}
