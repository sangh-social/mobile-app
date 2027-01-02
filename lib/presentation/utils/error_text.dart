import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/l10n/app_localizations.dart';

/// What the user reads when a call fails. A screen handles the codes that only it
/// can get, such as `handle_taken`, and leaves the rest to this.
String errorText(AppLocalizations l10n, AppError error) {
  if (error.type == ErrorType.network) return l10n.errorNetwork;
  return switch (error.code) {
    'rate_limited' => _tryAgainIn(l10n, error.retryAfter),
    'service_unavailable' || 'provider_unavailable' => l10n.errorUnavailable,
    'unauthenticated' || 'token_expired' => l10n.errorSignedOut,
    'app_update_required' => l10n.updateTitle,
    _ => switch (error.requestId) {
      final id? => l10n.errorUnexpectedWithId(id),
      null => l10n.errorUnexpected,
    },
  };
}

/// For a code that could not be emailed.
String sendCodeErrorText(AppLocalizations l10n, AppError error) =>
    error.code == 'service_unavailable'
    ? l10n.codeNotSent
    : errorText(l10n, error);

/// Rounds up, so that the user never tries too early.
String _tryAgainIn(AppLocalizations l10n, Duration? wait) {
  if (wait == null) return l10n.errorRateLimited;
  final seconds = wait.inSeconds;
  return switch (seconds) {
    <= 60 => l10n.errorRateLimitedSeconds(seconds),
    <= 3600 => l10n.errorRateLimitedMinutes((seconds / 60).ceil()),
    _ => l10n.errorRateLimitedHours((seconds / 3600).ceil()),
  };
}
