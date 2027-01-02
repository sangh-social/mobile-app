// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sangh';

  @override
  String get tabFeed => 'Feed';

  @override
  String get tabGroups => 'Groups';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabNotifications => 'Notifications';

  @override
  String get notFoundTitle => 'We can\'t find that page';

  @override
  String get notFoundAction => 'Go to your feed';

  @override
  String get updateTitle => 'Update Sangh to continue';

  @override
  String get updateBody =>
      'This version is no longer supported. Install the latest one to keep using Sangh.';

  @override
  String get errorNetwork =>
      'Can\'t reach Sangh. Check your internet connection and try again.';

  @override
  String get errorUnavailable =>
      'Sangh isn\'t available right now. Try again in a moment.';

  @override
  String get errorSignedOut =>
      'You\'ve been signed out. Sign in again to continue.';

  @override
  String get errorRateLimited => 'Too many attempts. Try again later.';

  @override
  String errorRateLimitedSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return 'Too many attempts. Try again in $_temp0.';
  }

  @override
  String errorRateLimitedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return 'Too many attempts. Try again in $_temp0.';
  }

  @override
  String errorRateLimitedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return 'Too many attempts. Try again in $_temp0.';
  }

  @override
  String get errorUnexpected => 'Something went wrong. Try again.';

  @override
  String errorUnexpectedWithId(String requestId) {
    return 'Something went wrong. Try again.\nError ID: $requestId';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String get emailTitle => 'Your groups,\nall in one place.';

  @override
  String get emailBody =>
      'Sign in to see your friends, family, clubs and teams.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailSend => 'Email me a code';

  @override
  String get emailSending => 'Sending your code';

  @override
  String get emailNote => 'No password needed. The code works for 10 minutes.';

  @override
  String get emailInvalid => 'Enter an email address, like you@example.com.';

  @override
  String get codeNotSent =>
      'We couldn\'t send your code. Try again in a moment.';

  @override
  String get codeTitle => 'Enter your code';

  @override
  String get codeLabel => '6-digit code';

  @override
  String get codeNote =>
      'Paste the code or type it. We\'ll continue by ourselves.';

  @override
  String get codeChecking => 'Checking your code…';

  @override
  String get codeWrong =>
      'That code didn\'t work. Check it or ask for a new one.';

  @override
  String get codeResend => 'Resend code';

  @override
  String get codeChangeEmail => 'Use a different email';

  @override
  String get accountSuspended =>
      'This account is suspended, so you can\'t sign in.';

  @override
  String get welcomeBack => 'Welcome back! Your account is restored.';

  @override
  String get detailsTitle => 'Welcome to Sangh';

  @override
  String get detailsBody =>
      'Tell people who you are. This is how you\'ll show up in your groups.';

  @override
  String get nameLabel => 'Your name';

  @override
  String get nameHint => 'First and last name';

  @override
  String get nameNote => 'Shown on your posts and comments.';

  @override
  String get nameMissing => 'Enter your name.';

  @override
  String get nameRefused => 'This name can\'t be used. Try another.';

  @override
  String get handleLabel => 'Username';

  @override
  String get handleHint => 'yourname';

  @override
  String get handleRules =>
      '3 to 20 characters: letters, numbers, dots and underscores.';

  @override
  String get handleTooShort => 'At least 3 characters.';

  @override
  String get handleWrongCharacter =>
      'Only letters, numbers, dots and underscores.';

  @override
  String get handleWrongDots => 'Use single dots, and not at the start or end.';

  @override
  String get handleChecking => 'Checking…';

  @override
  String get handleCheckAgain => 'Check again';

  @override
  String get previewTitle => 'How you\'ll appear';

  @override
  String get adult => 'I\'m 18 or older';

  @override
  String get detailsNote =>
      'You can add a photo and bio later from your profile.';

  @override
  String get detailsContinue => 'Continue';

  @override
  String get detailsSaving => 'Saving your details';

  @override
  String get loading => 'Loading';

  @override
  String get feedEmptyTitle => 'Your feed starts with a group';

  @override
  String get feedEmptyBody =>
      'Posts from the groups you\'re in and the ones you follow show up here, newest first.';

  @override
  String codeBody(String email) {
    return 'We sent a 6-digit code to $email. It works for 10 minutes.';
  }

  @override
  String codeResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String handleTaken(String handle) {
    return '@$handle is taken. Try another.';
  }

  @override
  String handleAvailable(String handle) {
    return '@$handle is available. You can change it later.';
  }

  @override
  String nameTooLong(int max) {
    return 'Use at most $max characters.';
  }
}
