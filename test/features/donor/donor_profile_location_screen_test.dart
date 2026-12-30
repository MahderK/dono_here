import 'dart:async';

import 'package:dono_here/core/providers/location_providers.dart';
import 'package:dono_here/core/services/location_service.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/domain/models/user.dart';
import 'package:dono_here/features/auth/presentation/providers/current_user_provider.dart';
import 'package:dono_here/features/donor/presentation/donor_profile_screen.dart';
import 'package:dono_here/features/donor/presentation/providers/location_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_location_service.dart';

// A user with no donor profile yet (default in-memory repository).
final _user = User(
  id: 'user-new',
  fullName: 'New Donor',
  email: 'new@example.com',
  phoneNumber: '0911000000',
  role: UserRole.donor,
  createdAt: DateTime.utc(2026, 1, 1),
);

Future<void> _pumpScreen(WidgetTester tester, FakeLocationService location) {
  return tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        currentUserProvider.overrideWithValue(_user),
        locationServiceProvider.overrideWithValue(location),
      ],
      child: const MaterialApp(
        localizationsDelegates: [DefaultMaterialLocalizations.delegate],
        home: DonorProfileScreen(),
      ),
    ),
  );
}

Future<void> _tapUseLocation(WidgetTester tester) async {
  final button = find.text('Use my current location');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('granted: shows the found message and the nearest area', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      FakeLocationService(
        const LocationFound(latitude: 8.9961, longitude: 38.7860),
      ),
    );
    await tester.pumpAndSettle();

    await _tapUseLocation(tester);

    expect(
      find.text(LocationOutcome.found.message('Bole')!),
      findsOneWidget,
    );
    expect(find.text('Bole'), findsWidgets);
    expect(find.text('Open app settings'), findsNothing);
  });

  // Every problem shows its own message (and its own recovery button).
  final problems = {
    LocationFailure.permissionDenied: LocationOutcome.denied,
    LocationFailure.permissionPermanentlyDenied:
        LocationOutcome.permanentlyDenied,
    LocationFailure.serviceDisabled: LocationOutcome.serviceDisabled,
    LocationFailure.timedOut: LocationOutcome.timedOut,
    LocationFailure.unknown: LocationOutcome.failed,
  };
  for (final entry in problems.entries) {
    testWidgets('${entry.key.name}: shows "${entry.value.name}" message', (
      tester,
    ) async {
      await _pumpScreen(
        tester,
        FakeLocationService(LocationUnavailable(entry.key)),
      );
      await tester.pumpAndSettle();

      await _tapUseLocation(tester);

      expect(find.text(entry.value.message('')!), findsOneWidget);
      expect(find.text(entry.value.recoveryLabel!), findsOneWidget);
      // The other problems' messages are not shown.
      for (final other in problems.values.where((o) => o != entry.value)) {
        expect(find.text(other.message('')!), findsNothing);
      }
    });
  }

  testWidgets('outside Addis Ababa: asks the donor to choose an area', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      FakeLocationService(
        const LocationFound(latitude: -1.2921, longitude: 36.8219),
      ),
    );
    await tester.pumpAndSettle();

    await _tapUseLocation(tester);

    expect(
      find.text(LocationOutcome.outsideAddisAbaba.message('')!),
      findsOneWidget,
    );
  });

  testWidgets('blocked permission: the button opens the app settings', (
    tester,
  ) async {
    final fake = FakeLocationService(
      const LocationUnavailable(LocationFailure.permissionPermanentlyDenied),
    );
    await _pumpScreen(tester, fake);
    await tester.pumpAndSettle();
    await _tapUseLocation(tester);

    final recover = find.text('Open app settings');
    await tester.ensureVisible(recover);
    await tester.tap(recover);
    await tester.pumpAndSettle();

    expect(fake.openAppSettingsCount, 1);
  });

  testWidgets('shows "Finding your location..." while waiting', (tester) async {
    final fake = FakeLocationService(
      const LocationFound(latitude: 8.9961, longitude: 38.7860),
    )..hold = Completer<LocationResult>();
    await _pumpScreen(tester, fake);
    await tester.pumpAndSettle();

    final button = find.text('Use my current location');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text('Finding your location...'), findsOneWidget);

    fake.hold!.complete(
      const LocationFound(latitude: 8.9961, longitude: 38.7860),
    );
    await tester.pumpAndSettle();
    expect(find.text('Finding your location...'), findsNothing);
  });

  testWidgets('the location button has a visible text label', (tester) async {
    await _pumpScreen(
      tester,
      FakeLocationService(
        const LocationUnavailable(LocationFailure.unknown),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Use my current location'), findsOneWidget);
    expect(find.byIcon(Icons.my_location), findsOneWidget);
  });
}
