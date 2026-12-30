import 'dart:async';

import 'package:dono_here/core/providers/location_providers.dart';
import 'package:dono_here/core/providers/repository_providers.dart';
import 'package:dono_here/core/services/location_service.dart';
import 'package:dono_here/data/seed/seed_data.dart';
import 'package:dono_here/domain/models/enums.dart';
import 'package:dono_here/features/auth/presentation/providers/current_user_provider.dart';
import 'package:dono_here/features/donor/presentation/providers/donor_profile_providers.dart';
import 'package:dono_here/features/donor/presentation/providers/location_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_location_service.dart';

/// Seed user 'user-1' has no donor profile yet.
ProviderContainer _container(FakeLocationService location) {
  final container = ProviderContainer(
    overrides: [
      currentUserProvider.overrideWith((ref) => SeedData.sample().users.first),
      locationServiceProvider.overrideWithValue(location),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

// A position in Bole, with more decimals than we keep.
const _boleFix = LocationFound(latitude: 8.99612, longitude: 38.78604);

void main() {
  group('Use my current location', () {
    test(
      'granted: fills area and coarse coordinates in the draft only',
      () async {
        final container = _container(FakeLocationService(_boleFix));
        await container.read(myDonorProfileProvider.future);

        await container
            .read(donorProfileFormProvider.notifier)
            .useCurrentLocation();

        final form = container.read(donorProfileFormProvider);
        expect(form.locationOutcome, LocationOutcome.found);
        expect(form.area, 'Bole');
        expect(form.latitude, 9.0);
        expect(form.longitude, 38.79);
        expect(form.locationOutcome.isProblem, isFalse);
        // Never silently saved: the repository still has no profile.
        expect(
          await container.read(donorRepositoryProvider).getByUserId('user-1'),
          isNull,
        );
      },
    );

    test('shows "locating" while waiting for the position', () async {
      final fake = FakeLocationService(_boleFix)
        ..hold = Completer<LocationResult>();
      final container = _container(fake);
      await container.read(myDonorProfileProvider.future);
      final notifier = container.read(donorProfileFormProvider.notifier);

      final pending = notifier.useCurrentLocation();
      expect(
        container.read(donorProfileFormProvider).locationOutcome,
        LocationOutcome.locating,
      );

      // A second tap while waiting does nothing.
      await notifier.useCurrentLocation();
      expect(fake.getCount, 1);

      fake.hold!.complete(_boleFix);
      await pending;
      expect(
        container.read(donorProfileFormProvider).locationOutcome,
        LocationOutcome.found,
      );
    });

    test('outside Addis Ababa: nothing is filled in', () async {
      final container = _container(
        FakeLocationService(
          const LocationFound(latitude: -1.2921, longitude: 36.8219),
        ),
      );
      await container.read(myDonorProfileProvider.future);

      await container
          .read(donorProfileFormProvider.notifier)
          .useCurrentLocation();

      final form = container.read(donorProfileFormProvider);
      expect(form.locationOutcome, LocationOutcome.outsideAddisAbaba);
      expect(form.area, isEmpty);
      expect(form.latitude, isNull);
    });

    // One test per failure: each ends in its own outcome (= its own message).
    final failures = {
      LocationFailure.permissionDenied: LocationOutcome.denied,
      LocationFailure.permissionPermanentlyDenied:
          LocationOutcome.permanentlyDenied,
      LocationFailure.serviceDisabled: LocationOutcome.serviceDisabled,
      LocationFailure.timedOut: LocationOutcome.timedOut,
      LocationFailure.unknown: LocationOutcome.failed,
    };
    for (final entry in failures.entries) {
      test('${entry.key.name}: ${entry.value.name}, draft untouched', () async {
        final container = _container(
          FakeLocationService(LocationUnavailable(entry.key)),
        );
        await container.read(myDonorProfileProvider.future);

        await container
            .read(donorProfileFormProvider.notifier)
            .useCurrentLocation();

        final form = container.read(donorProfileFormProvider);
        expect(form.locationOutcome, entry.value);
        expect(form.locationOutcome.isProblem, isTrue);
        expect(form.locationOutcome.message(form.area), isNotEmpty);
        expect(form.area, isEmpty);
        expect(form.latitude, isNull);
      });
    }

    test('every outcome has its own message', () {
      final messages = [
        for (final outcome in LocationOutcome.values) outcome.message('Bole'),
      ].whereType<String>().toList();
      // idle and locating have no message; the other seven are all different.
      expect(messages, hasLength(7));
      expect(messages.toSet(), hasLength(7));
    });
  });

  group('recovery actions', () {
    test('blocked permission opens the app settings', () async {
      final fake = FakeLocationService(
        const LocationUnavailable(LocationFailure.permissionPermanentlyDenied),
      );
      final container = _container(fake);
      await container.read(myDonorProfileProvider.future);
      final notifier = container.read(donorProfileFormProvider.notifier);
      await notifier.useCurrentLocation();

      await notifier.recoverFromLocationProblem();

      expect(fake.openAppSettingsCount, 1);
      expect(fake.openLocationSettingsCount, 0);
    });

    test('location services off opens the location settings', () async {
      final fake = FakeLocationService(
        const LocationUnavailable(LocationFailure.serviceDisabled),
      );
      final container = _container(fake);
      await container.read(myDonorProfileProvider.future);
      final notifier = container.read(donorProfileFormProvider.notifier);
      await notifier.useCurrentLocation();

      await notifier.recoverFromLocationProblem();

      expect(fake.openLocationSettingsCount, 1);
      expect(fake.openAppSettingsCount, 0);
    });

    test('denied, timeout and error offer a retry that works', () async {
      final fake = FakeLocationService(
        const LocationUnavailable(LocationFailure.timedOut),
      );
      final container = _container(fake);
      await container.read(myDonorProfileProvider.future);
      final notifier = container.read(donorProfileFormProvider.notifier);
      await notifier.useCurrentLocation();
      expect(
        container.read(donorProfileFormProvider).locationOutcome.recoveryLabel,
        'Try again',
      );

      fake.result = _boleFix;
      await notifier.recoverFromLocationProblem();

      expect(fake.getCount, 2);
      expect(
        container.read(donorProfileFormProvider).locationOutcome,
        LocationOutcome.found,
      );
    });
  });

  group('area and coordinates stay together', () {
    test('choosing an area by hand moves the position to that area', () async {
      final container = _container(FakeLocationService(_boleFix));
      await container.read(myDonorProfileProvider.future);
      final notifier = container.read(donorProfileFormProvider.notifier);
      await notifier.useCurrentLocation();

      notifier.setArea('Piassa');

      final form = container.read(donorProfileFormProvider);
      expect(form.area, 'Piassa');
      expect(form.latitude, 9.0360);
      expect(form.longitude, 38.7510);
      expect(form.locationOutcome, LocationOutcome.idle);
    });

    test('saving after a location fix stores the coarse coordinates', () async {
      final container = _container(FakeLocationService(_boleFix));
      await container.read(myDonorProfileProvider.future);
      final notifier = container.read(donorProfileFormProvider.notifier);
      await notifier.useCurrentLocation();
      notifier.setBloodType(BloodType.bPositive);

      expect(await notifier.submit(), isTrue);

      final stored = await container
          .read(donorRepositoryProvider)
          .getByUserId('user-1');
      expect(stored!.area, 'Bole');
      expect(stored.latitude, 9.0);
      expect(stored.longitude, 38.79);
    });
  });
}
