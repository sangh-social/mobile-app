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
}
