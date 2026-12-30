import 'package:dono_here/core/theme/app_theme.dart';
import 'package:dono_here/core/widgets/async_state_views.dart';
import 'package:dono_here/core/widgets/stale_cache_banner.dart';
import 'package:dono_here/data/local/cache_status.dart';
import 'package:dono_here/features/auth/presentation/providers/auth_provider.dart';
import 'package:dono_here/features/donor/presentation/donor_profile_screen.dart';
import 'package:dono_here/features/requests/presentation/home_screen.dart';
import 'package:dono_here/features/requests/presentation/request_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material_ui;

void main() {
  Widget wrapWithTheme({
    required ThemeData theme,
    required Widget child,
    double textScale = 1.0,
  }) {
    return ProviderScope(
      child: MaterialApp(
        theme: theme,
        localizationsDelegates: const [
          material_ui.DefaultMaterialLocalizations.delegate,
        ],
        builder: (context, inner) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: inner ?? const SizedBox.shrink(),
        ),
        home: child,
      ),
    );
  }

  for (final entry in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    testWidgets(
      'shared state widgets meet accessibility guidelines (${entry.key} theme)',
      (tester) async {
        final handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            wrapWithTheme(
              theme: entry.value,
              child: Scaffold(
                body: ListView(
                  children: [
                    StaleCacheBanner(
                      status: CacheStatus.offline(
                        lastCachedAt: DateTime.utc(2026, 12, 20),
                      ),
                    ),
                    const LoadingStateView(label: 'Loading requests...'),
                    ErrorStateView(
                      message: 'Could not load requests. Please try again.',
                      onRetry: () {},
                    ),
                    EmptyStateView(
                      message: 'No requests yet.',
                      actionLabel: 'Create Request',
                      onAction: () {},
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pump();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        } finally {
          handle.dispose();
        }
      },
    );
  }

  for (final width in [360.0, 900.0]) {
    testWidgets(
      'HomeScreen does not overflow at ${width.toInt()}px and 200% text scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        await container
            .read(authProvider.notifier)
            .signIn(email: 'birhanu@example.com', password: 'password123');

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light,
              localizationsDelegates: const [
                material_ui.DefaultMaterialLocalizations.delegate,
              ],
              builder: (context, inner) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: inner ?? const SizedBox.shrink(),
              ),
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'RequestDetailScreen does not overflow at ${width.toInt()}px and 200% text scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapWithTheme(
            theme: AppTheme.light,
            textScale: 2.0,
            child: const RequestDetailScreen(requestId: 'req-1'),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('every IconButton on DonorProfileScreen has a tooltip label', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(authProvider.notifier)
        .signIn(email: 'birhanu@example.com', password: 'password123');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: const [
            material_ui.DefaultMaterialLocalizations.delegate,
          ],
          home: const DonorProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final iconButtons = tester.widgetList<IconButton>(find.byType(IconButton));
    for (final button in iconButtons) {
      expect(
        button.tooltip?.trim().isNotEmpty,
        isTrue,
        reason: 'IconButton must provide a tooltip for screen readers',
      );
    }
  });
}
