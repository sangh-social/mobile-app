import 'package:material_ui/material_ui.dart';

/// The palette of the "Sangh app UI" design. Widgets read these colours from
/// the theme, never from here.
class AppColors {
  AppColors._();

  static const _maroon = Color(0xFF550000);
  static const _white = Color(0xFFFFFFFF);
  static const _blush = Color(0xFFF7E4E4);

  static const lightBackground = Color(0xFFFAFAF9);
  static const _lightSurface = _white;
  static const _lightOutline = Color(0xFFE6E3E1);
  static const _lightText = Color(0xFF1A1416);

  static const darkBackground = Color(0xFF0E0D0E);
  static const _darkSurface = Color(0xFF1A1819);
  static const _darkOutline = Color(0xFF2F2B2C);
  static const _darkText = Color(0xFFF5F1F1);

  // The design has one brand colour, so secondary and tertiary repeat it.
  // Left out, Material would fill them with colours of its own.
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: _maroon,
    onPrimary: _white,
    primaryContainer: _blush,
    onPrimaryContainer: _maroon,
    secondary: _maroon,
    onSecondary: _white,
    secondaryContainer: _blush,
    onSecondaryContainer: _maroon,
    tertiary: _maroon,
    onTertiary: _white,
    tertiaryContainer: _blush,
    onTertiaryContainer: _maroon,
    error: Color(0xFFE5484D),
    onError: _lightText,
    surface: _lightSurface,
    onSurface: _lightText,
    onSurfaceVariant: Color(0xFF6B6265),
    surfaceDim: lightBackground,
    surfaceBright: _lightSurface,
    surfaceContainerLowest: _lightSurface,
    surfaceContainerLow: lightBackground,
    surfaceContainer: _lightSurface,
    surfaceContainerHigh: _lightSurface,
    surfaceContainerHighest: _lightOutline,
    outline: _lightOutline,
    outlineVariant: _lightOutline,
    inverseSurface: _lightText,
    onInverseSurface: lightBackground,
    inversePrimary: _blush,
    surfaceTint: Colors.transparent,
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: _maroon,
    onPrimary: _white,
    primaryContainer: _blush,
    onPrimaryContainer: _maroon,
    secondary: _maroon,
    onSecondary: _white,
    secondaryContainer: _blush,
    onSecondaryContainer: _maroon,
    tertiary: _maroon,
    onTertiary: _white,
    tertiaryContainer: _blush,
    onTertiaryContainer: _maroon,
    error: Color(0xFFFF6369),
    onError: darkBackground,
    surface: _darkSurface,
    onSurface: _darkText,
    onSurfaceVariant: Color(0xFFA9A0A2),
    surfaceDim: darkBackground,
    surfaceBright: _darkSurface,
    surfaceContainerLowest: darkBackground,
    surfaceContainerLow: _darkSurface,
    surfaceContainer: _darkSurface,
    surfaceContainerHigh: _darkSurface,
    surfaceContainerHighest: _darkOutline,
    outline: _darkOutline,
    outlineVariant: _darkOutline,
    inverseSurface: _darkText,
    onInverseSurface: darkBackground,
    inversePrimary: _maroon,
    surfaceTint: Colors.transparent,
  );
}
