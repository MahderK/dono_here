/// What the "Use my current location" button is doing / did. Each problem has
/// its own message and recovery action (see the Final plan, F2).
enum LocationOutcome {
  idle,
  locating,
  found,
  denied,
  permanentlyDenied,
  serviceDisabled,
  timedOut,
  failed,
  outsideAddisAbaba;

  /// True for every outcome the user should see as a problem.
  bool get isProblem => switch (this) {
    LocationOutcome.idle ||
    LocationOutcome.locating ||
    LocationOutcome.found => false,
    _ => true,
  };

  /// The message shown under the button (null = nothing to show).
  String? message(String area) => switch (this) {
    LocationOutcome.idle || LocationOutcome.locating => null,
    LocationOutcome.found =>
      'Location found. Your area is set to $area. Review it, then tap Save profile.',
    LocationOutcome.denied =>
      'Location permission denied. Enter your area manually.',
    LocationOutcome.permanentlyDenied =>
      'Location is blocked in Settings. Enable it there or enter your area manually.',
    LocationOutcome.serviceDisabled =>
      'Location services are turned off. Enable them in Settings.',
    LocationOutcome.timedOut =>
      'Finding your location took too long. Try again.',
    LocationOutcome.failed =>
      'Something went wrong while finding your location. Try again.',
    LocationOutcome.outsideAddisAbaba =>
      'Your location looks like it is outside Addis Ababa. Choose your area manually.',
  };

  /// Label of the recovery button (null = no recovery action).
  String? get recoveryLabel => switch (this) {
    LocationOutcome.permanentlyDenied => 'Open app settings',
    LocationOutcome.serviceDisabled => 'Open location settings',
    LocationOutcome.denied ||
    LocationOutcome.timedOut ||
    LocationOutcome.failed => 'Try again',
    _ => null,
  };
}
