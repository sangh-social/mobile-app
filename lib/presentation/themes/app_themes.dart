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

  static const _buttonSize = Size(64, 54);
  static final _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(17),
  );
  static final _fieldRadius = BorderRadius.circular(16);

  /// The sizes the design uses. Muted text takes its colour where it is used.
  static const _text = TextTheme(
    headlineLarge: TextStyle(
      fontSize: 30,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      height: 1.5,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    ),
    bodyLarge: TextStyle(fontSize: 14, height: 1.5, letterSpacing: 0),
    bodyMedium: TextStyle(fontSize: 14, height: 1.55, letterSpacing: 0),
    bodySmall: TextStyle(fontSize: 12, height: 1.5, letterSpacing: 0),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 1.5,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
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
      textTheme: _text,
      extensions: [status],
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _buttonSize,
          shape: _buttonShape,
          disabledBackgroundColor: colors.primary.withValues(alpha: 0.45),
          disabledForegroundColor: colors.onPrimary.withValues(alpha: 0.45),
        ),
      ),
      // By default these draw `primary` on the background.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: emphasis),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: emphasis,
          disabledForegroundColor: colors.onSurfaceVariant,
          minimumSize: _buttonSize,
          shape: _buttonShape,
          side: BorderSide(color: colors.outline),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14, // the border adds 4
          vertical: 16.5,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: _fieldRadius,
          borderSide: BorderSide(color: colors.outline),
        ),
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
          borderRadius: _fieldRadius,
          borderSide: BorderSide(color: emphasis, width: 2),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: emphasis,
        selectionColor: emphasis.withValues(alpha: 0.3),
        selectionHandleColor: emphasis,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: emphasis),
    );
  }
}
