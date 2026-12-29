import 'package:material_ui/material_ui.dart';

extension ColorSchemeExtension on ColorScheme {
  /// For brand marks, links, focus borders and anything else drawn straight on
  /// the background. Maroon cannot be seen on the dark background, so
  /// [primary] is only ever a fill with [onPrimary] on top.
  Color get emphasis => brightness == Brightness.light ? primary : onSurface;
}
