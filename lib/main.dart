
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/providers/repository_providers.dart';
import 'data/firestore/cloud_firestore_adapter.dart';
import 'data/firestore/firestore_donor_repository.dart';
import 'data/firestore/firestore_user_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Keeps a copy of loaded data on the phone, so it is there after a restart
  // and without a connection.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  final firestore = CloudFirestoreAdapter(FirebaseFirestore.instance);

  runApp(
    ProviderScope(
      // Only the running app uses Firestore; tests keep the in-memory data.
      overrides: [
        donorRepositoryProvider.overrideWithValue(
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
