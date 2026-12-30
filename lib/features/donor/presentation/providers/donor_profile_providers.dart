import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/location_providers.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/utils/addis_area_locations.dart';
import '../../../../core/utils/geo.dart';
import '../../../../domain/models/donor_profile.dart';
import '../../../../domain/models/enums.dart';

import '../../../auth/presentation/providers/current_user_provider.dart';
import 'donor_profile_form_state.dart';
import 'location_outcome.dart';

// The form has no map yet, so new profiles get a default location
// (central Addis Ababa). "Nearby" in M1 is matched by the area name instead.
const double _defaultLatitude = 9.0300;
const double _defaultLongitude = 38.7400;

/// Loads and saves the signed-in user's donor profile (null = no profile yet).
final myDonorProfileProvider =
    AsyncNotifierProvider<MyDonorProfileNotifier, DonorProfile?>(
      MyDonorProfileNotifier.new,
      retry: (retryCount, error) => null,
    );

class MyDonorProfileNotifier extends AsyncNotifier<DonorProfile?> {
  @override
  Future<DonorProfile?> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return null;
    return ref.watch(donorRepositoryProvider).getByUserId(user.id);
  }

  Future<void> save(DonorProfile profile) async {
    final saved = await ref
        .read(donorRepositoryProvider)
        .saveDonorProfile(profile);
    state = AsyncData(saved);
  }
}

/// The in-progress form: draft values, validation errors, saving flag.
final donorProfileFormProvider =
    NotifierProvider<DonorProfileFormNotifier, DonorProfileFormState>(
      DonorProfileFormNotifier.new,
    );

class DonorProfileFormNotifier extends Notifier<DonorProfileFormState> {
  @override
  DonorProfileFormState build() {
    // Starts from the saved profile (if any); rebuilt whenever it changes.
    final saved = ref.watch(myDonorProfileProvider).value;
    if (saved == null) return const DonorProfileFormState();
    return DonorProfileFormState(
      bloodType: saved.bloodType,
      area: saved.area,
      lastDonation: saved.lastDonation,
      latitude: saved.latitude,
      longitude: saved.longitude,
      isAvailable: saved.isAvailable,
      isVisible: saved.isVisible,
    );
  }

  void setBloodType(BloodType? value) =>
      state = state.copyWith(bloodType: value, bloodTypeError: null);

  /// A manually chosen area also moves the draft position to that area's
  /// centre, so the saved coordinates always match the saved area.
  void setArea(String value) {
    final center = addisAreaCenter(value);
    state = state.copyWith(
      area: value,
      areaError: null,
      latitude: center?.latitude ?? state.latitude,
      longitude: center?.longitude ?? state.longitude,
      locationOutcome: LocationOutcome.idle,
    );
  }

  void setLastDonation(DateTime? value) =>
      state = state.copyWith(lastDonation: value);

  void setAvailable(bool value) => state = state.copyWith(isAvailable: value);

  void setVisible(bool value) => state = state.copyWith(isVisible: value);

  /// "Use my current location": reads the phone's approximate location once
  /// and puts the nearest area and coarse coordinates into the DRAFT form.
  /// Nothing is saved until the donor taps Save profile.
  Future<void> useCurrentLocation() async {
    if (state.locationOutcome == LocationOutcome.locating) return;
    state = state.copyWith(locationOutcome: LocationOutcome.locating);

    final result = await ref.read(locationServiceProvider).getCurrentLocation();
    if (state.locationOutcome != LocationOutcome.locating) return;
    switch (result) {
      case LocationFound(:final latitude, :final longitude):
        final coarseLatitude = coarsenCoordinate(latitude);
        final coarseLongitude = coarsenCoordinate(longitude);
        final area = nearestAddisArea(coarseLatitude, coarseLongitude);
        if (area == null) {
          state = state.copyWith(
            locationOutcome: LocationOutcome.outsideAddisAbaba,
          );
          return;
        }
        state = state.copyWith(
          area: area,
          areaError: null,
          latitude: coarseLatitude,
          longitude: coarseLongitude,
          locationOutcome: LocationOutcome.found,
        );
      case LocationUnavailable(:final failure):
        state = state.copyWith(locationOutcome: _outcomeFor(failure));
    }
  }

  /// The button under a location problem: open the right Settings page, or
  /// simply try again.
  Future<void> recoverFromLocationProblem() async {
    final service = ref.read(locationServiceProvider);
    switch (state.locationOutcome) {
      case LocationOutcome.permanentlyDenied:
        try {
          await service.openAppSettings();
        } catch (_) {
          state = state.copyWith(locationOutcome: LocationOutcome.failed);
        }
      case LocationOutcome.serviceDisabled:
        try {
          await service.openLocationSettings();
        } catch (_) {
          state = state.copyWith(locationOutcome: LocationOutcome.failed);
        }
      case LocationOutcome.denied ||
          LocationOutcome.timedOut ||
          LocationOutcome.failed:
        await useCurrentLocation();
      default:
        break;
    }
  }

  LocationOutcome _outcomeFor(LocationFailure failure) => switch (failure) {
    LocationFailure.permissionDenied => LocationOutcome.denied,
    LocationFailure.permissionPermanentlyDenied =>
      LocationOutcome.permanentlyDenied,
    LocationFailure.serviceDisabled => LocationOutcome.serviceDisabled,
    LocationFailure.timedOut => LocationOutcome.timedOut,
    LocationFailure.unknown => LocationOutcome.failed,
  };

  /// Validates and saves. Returns true when the profile was saved.
  Future<bool> submit() async {
    final bloodType = state.bloodType;
    final area = state.area.trim();
    if (bloodType == null || area.isEmpty) {
      state = state.copyWith(
        bloodTypeError: bloodType == null ? 'Choose your blood type' : null,
        areaError: area.isEmpty ? 'Choose your area' : null,
      );
      return false;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(saveError: 'Please sign in first');
      return false;
    }

    state = state.copyWith(isSaving: true, saveError: null);
    try {
      final existing = ref.read(myDonorProfileProvider).value;
      final now = DateTime.now();
      final profile = existing == null
          ? DonorProfile(
              id: 'donor-${user.id}',
              userId: user.id,
              area: area,
              bloodType: bloodType,
              lastDonation: state.lastDonation,
              latitude: state.latitude ?? _defaultLatitude,
              longitude: state.longitude ?? _defaultLongitude,
              isAvailable: state.isAvailable,
              isVisible: state.isVisible,
              updatedAt: now,
            )
          : existing.copyWith(
              area: area,
              bloodType: bloodType,
              lastDonation: state.lastDonation,
              latitude: state.latitude ?? existing.latitude,
              longitude: state.longitude ?? existing.longitude,
              isAvailable: state.isAvailable,
              isVisible: state.isVisible,
              updatedAt: now,
            );
      // Saving updates myDonorProfileProvider, which rebuilds this form state
      // from the saved profile (and clears isSaving).
      await ref.read(myDonorProfileProvider.notifier).save(profile);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, saveError: 'Could not save: $e');
      return false;
    }
  }
}
