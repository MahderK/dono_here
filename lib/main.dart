import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/providers/repository_providers.dart';
import 'data/local/shared_preferences_session_store.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/firestore_document_store.dart';
import 'data/repositories/firestore_donor_repository.dart';
import 'data/repositories/firestore_user_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final sessionStore = await SharedPreferencesSessionStore.create();

  runApp(
    ProviderScope(
      overrides: [
        sessionStoreProvider.overrideWithValue(sessionStore),
        authRepositoryProvider.overrideWith((ref) {
          return FirebaseAuthRepository(
            firebaseAuth: fb.FirebaseAuth.instance,
            firestore: FirebaseFirestore.instance,
            sessionStore: ref.watch(sessionStoreProvider),
          );
        }),
        donorRepositoryProvider.overrideWith((ref) {
          return FirestoreDonorRepository(
            FirebaseFirestoreDocumentStore(ref.watch(firestoreProvider)),
          );
        }),
        userRepositoryProvider.overrideWith((ref) {
          return FirestoreUserRepository(
            FirebaseFirestoreDocumentStore(ref.watch(firestoreProvider)),
          );
        }),
      ],
      child: const DonoHereApp(),
    ),
  );
}
