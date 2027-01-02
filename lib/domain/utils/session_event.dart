/// What the HTTP layer tells the rest of the app, whichever request found out.
enum SessionEvent {
  /// The server ended the session, and the tokens are already cleared.
  ended,

  /// The server refused a request, because onboarding is not done.
  onboardingRequired,

  /// The server refuses this version of the app.
  updateRequired,
}
