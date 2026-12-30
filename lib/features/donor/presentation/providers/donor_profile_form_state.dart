import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/models/enums.dart';
import 'location_outcome.dart';

part 'donor_profile_form_state.freezed.dart';

/// The draft values of the donor profile form plus validation / saving state.
@freezed
abstract class DonorProfileFormState with _$DonorProfileFormState {
  const factory DonorProfileFormState({
    BloodType? bloodType,
    @Default('') String area,
    DateTime? lastDonation,

    /// Approximate position that goes with [area] (null = keep what is saved,
    /// or the default for a new profile).
    double? latitude,
    double? longitude,
    @Default(true) bool isAvailable,
    @Default(true) bool isVisible,
    @Default(false) bool isSaving,
    @Default(LocationOutcome.idle) LocationOutcome locationOutcome,
    String? bloodTypeError,
    String? areaError,
    String? saveError,
  }) = _DonorProfileFormState;
}
