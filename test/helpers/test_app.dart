import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/fonts.gen.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/themes/app_themes.dart';

/// Tests draw text as square boxes unless the real font is loaded.
Future<void> loadFonts() async {
  final loader = FontLoader(FontFamily.poppins);
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
  }
  await loader.load();
}

/// Shows one screen with the app's theme and texts.
Widget testApp(Widget screen, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: brightness == Brightness.light ? AppThemes.light : AppThemes.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    );

/// Gives the test a phone of this size in dp, and its text scale.
void setPhone(
  WidgetTester tester,
  Size size, {
  double textScale = 1,
  double keyboard = 0,
}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}
