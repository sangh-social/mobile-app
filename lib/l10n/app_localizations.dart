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

  /// Button that repeats what failed
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Title of the first sign-in screen
  ///
  /// In en, this message translates to:
  /// **'Your groups,\nall in one place.'**
  String get emailTitle;

  /// Under emailTitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your friends, family, clubs and teams.'**
  String get emailBody;

  /// Label of the email field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// Example inside the empty email field
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// Button that sends the sign-in code
  ///
  /// In en, this message translates to:
  /// **'Email me a code'**
  String get emailSend;

  /// Read out while the code is being sent
  ///
  /// In en, this message translates to:
  /// **'Sending your code'**
  String get emailSending;

  /// Under the emailSend button
  ///
  /// In en, this message translates to:
  /// **'No password needed. The code works for 10 minutes.'**
  String get emailNote;

  /// Under the email field
  ///
  /// In en, this message translates to:
  /// **'Enter an email address, like you@example.com.'**
  String get emailInvalid;

  /// The server could not send the email
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your code. Try again in a moment.'**
  String get codeNotSent;

  /// Title of the screen that asks for the emailed code
  ///
  /// In en, this message translates to:
  /// **'Enter your code'**
  String get codeTitle;

  /// Read out for the code field
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// Under the code boxes
  ///
  /// In en, this message translates to:
  /// **'Paste the code or type it. We\'ll continue by ourselves.'**
  String get codeNote;

  /// Under the code boxes, while the server checks the code
  ///
  /// In en, this message translates to:
  /// **'Checking your code…'**
  String get codeChecking;

  /// Under the code boxes
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Check it or ask for a new one.'**
  String get codeWrong;

  /// Button that sends a new code
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get codeResend;

  /// Button that goes back to the email field, on the code screen and on the details screen
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get changeEmail;

  /// Under the code boxes, for a suspended account
  ///
  /// In en, this message translates to:
  /// **'This account is suspended, so you can\'t sign in.'**
  String get accountSuspended;

  /// Shown once, when signing in brought back a deleted account
  ///
  /// In en, this message translates to:
  /// **'Welcome back! Your account is restored.'**
  String get welcomeBack;

  /// Title of the screen that asks for name, username and age
  ///
  /// In en, this message translates to:
  /// **'Welcome to Sangh'**
  String get detailsTitle;

  /// Under detailsTitle
  ///
  /// In en, this message translates to:
  /// **'Tell people who you are. This is how you\'ll show up in your groups.'**
  String get detailsBody;

  /// Label of the name field
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameLabel;

  /// Inside the empty name field
  ///
  /// In en, this message translates to:
  /// **'First and last name'**
  String get nameHint;

  /// Under the name field
  ///
  /// In en, this message translates to:
  /// **'Shown on your posts and comments.'**
  String get nameNote;

  /// Under the name field, when it is empty
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get nameMissing;

  /// Under the name field, when the server refused it
  ///
  /// In en, this message translates to:
  /// **'This name can\'t be used. Try another.'**
  String get nameRefused;

  /// Label of the username field
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get handleLabel;

  /// Example inside the empty username field
  ///
  /// In en, this message translates to:
  /// **'yourname'**
  String get handleHint;

  /// Under the username field
  ///
  /// In en, this message translates to:
  /// **'3 to 20 characters: letters, numbers, dots and underscores.'**
  String get handleRules;

  /// Under the username field
  ///
  /// In en, this message translates to:
  /// **'At least 3 characters.'**
  String get handleTooShort;

  /// Under the username field
  ///
  /// In en, this message translates to:
  /// **'Only letters, numbers, dots and underscores.'**
  String get handleWrongCharacter;

  /// Under the username field
  ///
  /// In en, this message translates to:
  /// **'Use single dots, and not at the start or end.'**
  String get handleWrongDots;

  /// Under the username field, while the server checks the username
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get handleChecking;

  /// Read out for the button that repeats a failed username check
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get handleCheckAgain;

  /// Card that shows the user's name and username
  ///
  /// In en, this message translates to:
  /// **'How you\'ll appear'**
  String get previewTitle;

  /// Checkbox the user must tick
  ///
  /// In en, this message translates to:
  /// **'I\'m 18 or older'**
  String get adult;

  /// Above the detailsContinue button
  ///
  /// In en, this message translates to:
  /// **'You can add a photo and bio later from your profile.'**
  String get detailsNote;

  /// Button that saves the user's details
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get detailsContinue;

  /// Read out while the details are being saved
  ///
  /// In en, this message translates to:
  /// **'Saving your details'**
  String get detailsSaving;

  /// Read out while a screen loads
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Title of the feed of someone without groups
  ///
  /// In en, this message translates to:
  /// **'Your feed starts with a group'**
  String get feedEmptyTitle;

  /// Under feedEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Posts from the groups you\'re in and the ones you follow show up here, newest first.'**
  String get feedEmptyBody;

  /// Under codeTitle
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. It works for 10 minutes.'**
  String codeBody(String email);

  /// Until a new code may be asked for
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String codeResendIn(String time);

  /// Under the username field
  ///
  /// In en, this message translates to:
  /// **'@{handle} is taken. Try another.'**
  String handleTaken(String handle);

  /// Under the username field
  ///
  /// In en, this message translates to:
  /// **'@{handle} is available. You can change it later.'**
  String handleAvailable(String handle);

  /// Under the name field
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters.'**
  String nameTooLong(int max);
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
