import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dono_here/core/providers/local_storage_providers.dart';
import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/core/widgets/async_state_views.dart';
import 'package:dono_here/data/local/cache_status.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/repositories/blood_request_repository.dart';
import 'package:dono_here/features/requests/presentation/create_request_screen.dart';
import 'package:dono_here/features/requests/presentation/my_requests_screen.dart';
import 'package:dono_here/features/requests/presentation/providers/requests_providers.dart';

/// Models CachedBloodRequestRepository: offline with cached items returns them
/// and reports offline status; offline with an empty cache rethrows the error.
class _OfflineCapableRequestRepository implements BloodRequestRepository {
  _OfflineCapableRequestRepository(this.items);

  List<BloodRequest> items;
  bool isOffline = false;
  CacheStatusNotifier? statusNotifier;

  @override
  Future<List<BloodRequest>> getOpenRequests() async => items;

  @override
  Future<BloodRequest?> getRequest(String id) async => null;

  @override
  Future<List<BloodRequest>> getRequestsByRequester(String requesterId) async {
    // Suspend so provider status updates happen after the FutureProvider build.
    await Future<void>.delayed(Duration.zero);
    if (isOffline) {
      statusNotifier?.update(
        CacheStatus.offline(lastCachedAt: DateTime.utc(2026, 12, 10)),
      );
      if (items.isEmpty) throw StateError('network down');
    } else {
      statusNotifier?.update(const CacheStatus.live());
    }
    return items.where((r) => r.requesterId == requesterId).toList();
  }

  @override
  Future<BloodRequest> saveRequest(BloodRequest request) async => request;
}

ProviderScope _scopeFor(String userId, Widget child) {
  return ProviderScope(
    overrides: [currentRequesterIdProvider.overrideWithValue(userId)],
    child: child,
  );
}

void main() {
  testWidgets('My Requests lists the current user\'s requests', (tester) async {
    await tester.pumpWidget(
      _scopeFor('user-1', const MaterialApp(home: MyRequestsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tikur Anbessa'), findsOneWidget);
  });

  testWidgets('My Requests shows an empty state when there are none', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [currentRequesterIdProvider.overrideWithValue('user-2')],
        child: const MaterialApp(home: MyRequestsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No requests yet'), findsOneWidget);
  });

  testWidgets('Create request form validates required fields', (tester) async {
    await tester.pumpWidget(
      _scopeFor('user-1', const MaterialApp(home: CreateRequestScreen())),
    );

    final submit = find.text('Submit request');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();

    expect(find.text('Select a blood type'), findsOneWidget);
    expect(find.text('Enter the hospital name'), findsOneWidget);
  });

  testWidgets('My Requests shows cached data and offline banner when offline', (
    tester,
  ) async {
    final cached = BloodRequest(
      id: 'cached-1',
      requesterId: 'user-1',
      hospital: 'Cached Hospital',
      area: 'Bole',
      bloodTypeNeeded: BloodType.oPositive,
      unitsNeeded: 1,
      latitude: 9.03,
      longitude: 38.74,
      urgency: RequestUrgency.medium,
      status: RequestStatus.open,
      createdAt: DateTime.utc(2026, 12, 10),
    );
    final repository = _OfflineCapableRequestRepository([cached])
      ..isOffline = true;
    final container = ProviderContainer(
      overrides: [
        currentRequesterIdProvider.overrideWithValue('user-1'),
        bloodRequestRepositoryProvider.overrideWith((ref) {
          repository.statusNotifier = ref.read(
            bloodRequestCacheStatusProvider.notifier,
          );
          return repository;
        }),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MyRequestsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cached Hospital'), findsOneWidget);
    expect(
      find.text('Offline — showing cached data saved 2026-12-10'),
      findsOneWidget,
    );
  });

  testWidgets(
    'My Requests shows an error with Retry when offline cache is empty',
    (tester) async {
      final repository = _OfflineCapableRequestRepository(const [])
        ..isOffline = true;
      final container = ProviderContainer(
        overrides: [
          currentRequesterIdProvider.overrideWithValue('user-1'),
          bloodRequestRepositoryProvider.overrideWith((ref) {
            repository.statusNotifier = ref.read(
              bloodRequestCacheStatusProvider.notifier,
            );
            return repository;
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: MyRequestsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(
        find.text('Could not load your requests. Please try again.'),
        findsOneWidget,
      );

      // Network returns with a fresh request; Retry reloads the list.
      repository
        ..isOffline = false
        ..items = [
          BloodRequest(
            id: 'live-1',
            requesterId: 'user-1',
            hospital: 'Live Hospital',
            area: 'Bole',
            bloodTypeNeeded: BloodType.oPositive,
            unitsNeeded: 1,
            latitude: 9.03,
            longitude: 38.74,
            urgency: RequestUrgency.medium,
            status: RequestStatus.open,
            createdAt: DateTime.utc(2026, 12, 11),
          ),
        ];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Live Hospital'), findsOneWidget);
      expect(find.byType(ErrorStateView), findsNothing);
    },
  );
}
