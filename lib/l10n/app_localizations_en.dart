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
}
