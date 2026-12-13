/// What the server says after a successful OTP verification.
enum AuthOutcome {
  /// Signed in, but onboarding has not been finished yet.
  onboardingIncomplete,

  /// Signed in and onboarding is done.
  onboardingComplete,
}
