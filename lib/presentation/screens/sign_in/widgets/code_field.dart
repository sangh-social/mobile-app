import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';

/// Six boxes that show what one field behind them holds. A single field lets the
/// phone paste or fill in the whole code, and screen readers see one field.
class CodeField extends StatelessWidget {
  const CodeField({
    required this.controller,
    required this.onChanged,
    this.wrong = false,
    this.readOnly = false,
    super.key,
  });

  static const length = 6;

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool wrong;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Large text needs a taller box.
    final height = max(58.0, MediaQuery.textScalerOf(context).scale(22) * 1.5);
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Row(
                spacing: 8,
                children: [
                  for (var i = 0; i < length; i++)
                    Expanded(child: _box(theme, i)),
                ],
              ),
            ),
          ),
          // The boxes draw the digits, so nothing of the field itself shows.
          Theme(
            data: theme.copyWith(
              textSelectionTheme: const TextSelectionThemeData(
                selectionColor: Colors.transparent,
                selectionHandleColor: Colors.transparent,
              ),
            ),
            child: Semantics(
              label: AppLocalizations.of(context).codeLabel,
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                autofocus: true,
                showCursor: false,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [CodeFormatter()],
                scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
                style: const TextStyle(color: Colors.transparent),
                decoration: InputDecoration(
                  constraints: BoxConstraints.tightFor(height: height),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                // Digits are only added or removed at the end.
                onTap: () => controller.selection = TextSelection.collapsed(
                  offset: controller.text.length,
                ),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(ThemeData theme, int index) {
    final colors = theme.colorScheme;
    final digits = controller.text;
    final strong = wrong || index == digits.length;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: strong ? colors.onSurface : colors.outline,
          width: strong ? 1.5 : 1,
        ),
      ),
      child: Text(
        index < digits.length ? digits[index] : '',
        style: theme.textTheme.titleLarge?.copyWith(letterSpacing: 0),
      ),
    );
  }
}

/// Keeps only digits, of any script, so a code pasted as `123 456` works. When there are more
/// than six, the new ones replace the old: typing after a wrong code starts again,
/// and a pasted code wins over what was typed.
@visibleForTesting
class CodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = _latinDigits(newValue.text);
    if (digits.length > CodeField.length) {
      if (digits.startsWith(oldValue.text)) {
        digits = digits.substring(oldValue.text.length);
      }
      digits = digits.substring(0, min(digits.length, CodeField.length));
    }
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }

  /// The zero of each script whose digits a keyboard may type. Unicode puts the
  /// other nine right after it.
  static const _zeros = [
    0x0030, // 0
    0x0660, 0x06F0, // Arabic, Persian and Urdu
    0x0966, 0x09E6, 0x0A66, 0x0AE6, // Devanagari, Bengali, Gurmukhi, Gujarati
    0x0B66, 0x0BE6, 0x0C66, 0x0CE6, 0x0D66, // Odia to Malayalam
    0x1C50, 0xABF0, // Ol Chiki (Santali), Meetei Mayek (Manipuri)
    0x0DE6, 0x0E50, 0x0ED0, 0x0F20, // Sinhala, Thai, Lao, Tibetan
    0x1040, 0x17E0, // Burmese, Khmer
    0xFF10, // full-width, from Chinese and Japanese keyboards
  ];

  static String _latinDigits(String text) => [
    for (final char in text.runes)
      for (final zero in _zeros)
        if (char >= zero && char <= zero + 9) char - zero,
  ].join();
}
