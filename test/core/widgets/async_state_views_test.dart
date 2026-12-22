import 'package:dono_here/core/widgets/async_state_views.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('LoadingStateView displays progress indicator and label', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoadingStateView(label: 'Loading requests...')),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading requests...'), findsOneWidget);
  });

  testWidgets('ErrorStateView renders message and invokes retry callback', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorStateView(
            message: 'Could not load data. Please try again.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Could not load data. Please try again.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('EmptyStateView renders message and optional action', (
    tester,
  ) async {
    var acted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateView(
            message: 'Nothing here yet.',
            actionLabel: 'Create Request',
            onAction: () => acted = true,
          ),
        ),
      ),
    );

    expect(find.text('Nothing here yet.'), findsOneWidget);
    await tester.tap(find.text('Create Request'));
    expect(acted, isTrue);
  });
}
