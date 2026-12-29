import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/fonts.gen.dart';
import 'package:sangh/presentation/themes/app_colors.dart';
import 'package:sangh/presentation/themes/extensions.dart';
import 'package:sangh/presentation/themes/sangh_status_colors.dart';

class AppThemes {
  AppThemes._();

  static final ThemeData light = _build(
    AppColors.light,
    AppColors.lightBackground,
    SanghStatusColors.light,
  );

  static final ThemeData dark = _build(
    AppColors.dark,
    AppColors.darkBackground,
    SanghStatusColors.dark,
  );

  static ThemeData _build(
    ColorScheme colors,
    Color background,
    SanghStatusColors status,
  ) {
    final emphasis = colors.emphasis;
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      fontFamily: FontFamily.poppins,
      extensions: [status],
      // By default these draw `primary` on the background.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: emphasis),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(foregroundColor: emphasis),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.error)
                ? colors.error
                : states.contains(WidgetState.focused)
                ? emphasis
                : colors.onSurfaceVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: emphasis, width: 2),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: emphasis,
        selectionColor: emphasis.withValues(alpha: 0.3),
        selectionHandleColor: emphasis,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: emphasis),
    );
  }
}
