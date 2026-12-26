import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material_ui;

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/async_state_views.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

class DonoHereApp extends ConsumerWidget {
  const DonoHereApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final auth = ref.watch(authProvider);

    return MaterialApp.router(
      title: 'Dono Here',
      routerConfig: router,
      // Some screens use material_ui widgets, which look up their own
      // MaterialLocalizations type rather than Flutter's.
      localizationsDelegates: const [
        material_ui.DefaultMaterialLocalizations.delegate,
      ],
      builder: (context, child) {
        if (auth.isInitialized) return child ?? const SizedBox.shrink();
        return const Scaffold(
          body: LoadingStateView(label: 'Starting Dono Here...'),
        );
      },
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
    );
  }
}
