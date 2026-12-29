import 'package:material_ui/material_ui.dart';

/// Success and warning, which [ColorScheme] does not have. Always shown with an
/// icon or label.
@immutable
class SanghStatusColors extends ThemeExtension<SanghStatusColors> {
  const SanghStatusColors({required this.success, required this.warning});

  static const light = SanghStatusColors(
    success: Color(0xFF1E8E3E),
    warning: Color(0xFFE8710A),
  );

  static const dark = SanghStatusColors(
    success: Color(0xFF5CCB7A),
    warning: Color(0xFFFFA94D),
  );

  final Color success;
  final Color warning;

  @override
  SanghStatusColors copyWith({Color? success, Color? warning}) =>
      SanghStatusColors(
        success: success ?? this.success,
        warning: warning ?? this.warning,
      );

  @override
  SanghStatusColors lerp(SanghStatusColors? other, double t) {
    if (other == null) return this;
    return SanghStatusColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}
