import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/presentation/themes/app_themes.dart';
import 'package:sangh/presentation/themes/extensions.dart';
import 'package:sangh/presentation/themes/sangh_status_colors.dart';

/// WCAG contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  // Written out from the "Sangh app UI" palette, not read from AppColors.
  final expected = {
    'light': (
      theme: AppThemes.light,
      roles: {
        'primary': 0xFF550000,
        'onPrimary': 0xFFFFFFFF,
        'primaryContainer': 0xFFF7E4E4,
        'onPrimaryContainer': 0xFF550000,
        'background': 0xFFFAFAF9,
        'surface': 0xFFFFFFFF,
        'outline': 0xFFE6E3E1,
        'text': 0xFF1A1416,
        'mutedText': 0xFF6B6265,
        'success': 0xFF1E8E3E,
        'warning': 0xFFE8710A,
        'error': 0xFFE5484D,
      },
    ),
    'dark': (
      theme: AppThemes.dark,
      roles: {
        'primary': 0xFF550000,
        'onPrimary': 0xFFFFFFFF,
        'primaryContainer': 0xFFF7E4E4,
        'onPrimaryContainer': 0xFF550000,
        'background': 0xFF0E0D0E,
        'surface': 0xFF1A1819,
        'outline': 0xFF2F2B2C,
        'text': 0xFFF5F1F1,
        'mutedText': 0xFFA9A0A2,
        'success': 0xFF5CCB7A,
        'warning': 0xFFFFA94D,
        'error': 0xFFFF6369,
      },
    ),
  };

  for (final MapEntry(key: mode, value: (:theme, :roles)) in expected.entries) {
    group(mode, () {
      final colors = theme.colorScheme;
      final background = theme.scaffoldBackgroundColor;

      test('matches the design palette', () {
        final status = theme.extension<SanghStatusColors>()!;
        final actual = {
          'primary': colors.primary,
          'onPrimary': colors.onPrimary,
          'primaryContainer': colors.primaryContainer,
          'onPrimaryContainer': colors.onPrimaryContainer,
          'background': background,
          'surface': colors.surface,
          'outline': colors.outline,
          'text': colors.onSurface,
          'mutedText': colors.onSurfaceVariant,
          'success': status.success,
          'warning': status.warning,
          'error': colors.error,
        }.map((role, color) => MapEntry(role, color.toARGB32()));
        expect(actual, roles);
      });

      test('text is readable', () {
        final pairs = {
          'text on background': (colors.onSurface, background),
          'text on surface': (colors.onSurface, colors.surface),
          'muted on background': (colors.onSurfaceVariant, background),
          'muted on surface': (colors.onSurfaceVariant, colors.surface),
          'emphasis on background': (colors.emphasis, background),
          'emphasis on surface': (colors.emphasis, colors.surface),
          'on primary': (colors.onPrimary, colors.primary),
          'on container': (colors.onPrimaryContainer, colors.primaryContainer),
          'on error': (colors.onError, colors.error),
          'snack bar': (colors.onInverseSurface, colors.inverseSurface),
          'snack bar action': (colors.inversePrimary, colors.inverseSurface),
        };
        for (final MapEntry(key: name, value: (text, fill)) in pairs.entries) {
          expect(contrast(text, fill), greaterThanOrEqualTo(4.5), reason: name);
        }
      });

      testWidgets('buttons and fields never draw maroon on the background', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  TextButton(onPressed: () {}, child: const Text('text')),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('outline'),
                  ),
                  const TextField(
                    autofocus: true,
                    decoration: InputDecoration(labelText: 'label'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final text in ['text', 'outline', 'label']) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          );
          expect(
            contrast(paragraph.text.style!.color!, background),
            greaterThanOrEqualTo(4.5),
            reason: text,
          );
        }
      });

      test('uses the bundled font', () {
        expect(theme.textTheme.bodyMedium?.fontFamily, 'Poppins');
      });
    });
  }
}
