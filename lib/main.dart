import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/local_storage_providers.dart';
import 'data/local/app_database.dart';
import 'data/local/drift_local_cache_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final database = AppDatabase();
  final cacheService = DriftLocalCacheService(database);

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(database),
        activeLocalCacheProvider.overrideWithValue(cacheService),
      ],
      child: const DonoHereApp(),
    ),
  );
}
