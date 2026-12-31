import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Name of the app, also read out for the wordmark
  ///
  /// In en, this message translates to:
  /// **'Sangh'**
  String get appName;

  /// Main tab: posts from the user's groups
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get tabFeed;

  /// Main tab: the user's groups
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get tabGroups;

  /// Main tab: find groups and people
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// Main tab: past notifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tabNotifications;

  /// Shown when a link opens a path the app does not have
  ///
  /// In en, this message translates to:
  /// **'We can\'t find that page'**
  String get notFoundTitle;

  /// Button on the page-not-found screen
  ///
  /// In en, this message translates to:
  /// **'Go to your feed'**
  String get notFoundAction;

  /// Shown when this version of the app is no longer supported
  ///
  /// In en, this message translates to:
  /// **'Update Sangh to continue'**
  String get updateTitle;

  /// Under updateTitle on the blocking update screen
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Install the latest one to keep using Sangh.'**
  String get updateBody;

  /// The request got no answer
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Sangh. Check your internet connection and try again.'**
  String get errorNetwork;

  /// The server cannot answer for now
  ///
  /// In en, this message translates to:
  /// **'Sangh isn\'t available right now. Try again in a moment.'**
  String get errorUnavailable;

  /// The session is over
  ///
  /// In en, this message translates to:
  /// **'You\'ve been signed out. Sign in again to continue.'**
  String get errorSignedOut;

  /// Rate limited, with no known waiting time
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get errorRateLimited;

  /// Rate limited
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {count, plural, =1{1 second} other{{count} seconds}}.'**
  String errorRateLimitedSeconds(int count);

  /// Rate limited
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {count, plural, =1{1 minute} other{{count} minutes}}.'**
  String errorRateLimitedMinutes(int count);

  /// Rate limited
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {count, plural, =1{1 hour} other{{count} hours}}.'**
  String errorRateLimitedHours(int count);

  /// Any error without its own text
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnexpected;

  /// The id lets a tester point us to the log line
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.\nError ID: {requestId}'**
  String errorUnexpectedWithId(String requestId);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
