import 'dart:async';

import 'package:dono_here/core/providers/local_storage_providers.dart';
import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/core/widgets/async_state_views.dart';
import 'package:dono_here/data/local/cache_status.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/models/user.dart';
import 'package:dono_here/domain/repositories/donor_repository.dart';
import 'package:dono_here/features/auth/presentation/providers/current_user_provider.dart';
import 'package:dono_here/features/donor/presentation/donor_profile_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _user = User(
  id: 'user-9',
  fullName: 'Test Donor',
  email: 'donor@example.com',
  phoneNumber: '0911000000',
  role: UserRole.donor,
  createdAt: DateTime.utc(2026, 1, 1),
);

final _profile = DonorProfile(
  id: 'donor-user-9',
  userId: 'user-9',
  area: 'Bole',
  bloodType: BloodType.oPositive,
  latitude: 9.03,
  longitude: 38.74,
  isAvailable: true,
  isVisible: true,
  updatedAt: DateTime.utc(2026, 12, 1),
);

/// A donor repository whose answer to getByUserId the test controls.
class _StubDonorRepository implements DonorRepository {
  _StubDonorRepository(this._onGetByUserId);

  final Future<DonorProfile?> Function() _onGetByUserId;

  @override
  Future<DonorProfile?> getByUserId(String userId) => _onGetByUserId();

  @override
  Future<DonorProfile?> getDonorProfile(String id) async => null;

  @override
  Future<List<DonorProfile>> getAvailableDonors() async => const [];

  @override
  Future<DonorProfile> saveDonorProfile(DonorProfile profile) async => profile;
}

Future<void> _pumpScreen(WidgetTester tester, DonorRepository repository) {
  return tester.pumpWidget(
    ProviderScope(
      // No automatic retries, so an error stays visible in the test.
      retry: (_, _) => null,
      overrides: [
        currentUserProvider.overrideWithValue(_user),
        donorRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(
        localizationsDelegates: [DefaultMaterialLocalizations.delegate],
        home: DonorProfileScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets('shows a loading indicator while the profile loads', (
    tester,
  ) async {
    final completer = Completer<DonorProfile?>();
    await _pumpScreen(tester, _StubDonorRepository(() => completer.future));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows the shared empty state when there is no profile yet', (
    tester,
  ) async {
    await _pumpScreen(tester, _StubDonorRepository(() async => null));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyStateView), findsOneWidget);
    expect(find.textContaining('No donor profile yet'), findsOneWidget);
    expect(find.text('Blood type'), findsWidgets);
  });

  testWidgets('shows the saved profile without the empty state', (
    tester,
  ) async {
    await _pumpScreen(tester, _StubDonorRepository(() async => _profile));
    await tester.pumpAndSettle();

    expect(find.byType(EmptyStateView), findsNothing);
    expect(find.text('O+'), findsWidgets);
  });

  testWidgets('shows an offline banner when the donor cache is stale', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWithValue(_user),
        donorRepositoryProvider.overrideWithValue(
          _StubDonorRepository(() async => _profile),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: [DefaultMaterialLocalizations.delegate],
          home: DonorProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.cloud_off), findsNothing);

    container
        .read(donorCacheStatusProvider.notifier)
        .update(CacheStatus.offline(lastCachedAt: DateTime.utc(2026, 12, 10)));
    await tester.pump();
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(
      find.text('Offline — showing cached data saved 2026-12-10'),
      findsOneWidget,
    );

    container
        .read(donorCacheStatusProvider.notifier)
        .update(CacheStatus.live());
    await tester.pump();
    expect(find.byIcon(Icons.cloud_off), findsNothing);
  });

  testWidgets('shows an error with Retry, and Retry loads again', (
    tester,
  ) async {
    var calls = 0;
    await _pumpScreen(
      tester,
      _StubDonorRepository(() async {
        calls++;
        if (calls == 1) throw StateError('offline');
        return _profile;
      }),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load your profile'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsNothing);
    expect(find.text('Blood type'), findsWidgets);
    expect(calls, 2);
  });
}
