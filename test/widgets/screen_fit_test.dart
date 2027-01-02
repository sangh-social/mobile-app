import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/key_screens.dart';
import '../helpers/test_app.dart';

/// An overflow fails a test by itself.
void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: open) in keyScreens.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name fits a small phone at text scale $scale', (
        tester,
      ) async {
        setPhone(tester, const Size(320, 568), textScale: scale);
        await open(tester, Brightness.light);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    }
  }

  for (final name in ['email', 'code', 'details']) {
    testWidgets('$name: the keyboard leaves the field in view', (tester) async {
      setPhone(tester, const Size(320, 568));
      await keyScreens[name]!(tester, Brightness.light);
      final field = find.byType(TextField).last;
      await tester.ensureVisible(field);
      await tester.tap(field);
      setPhone(tester, const Size(320, 568), keyboard: 260);
      await tester.pumpAndSettle();
      expect(tester.getRect(field).bottom, lessThan(568 - 260));
      if (name == 'email') {
        final button = find.byType(FilledButton);
        expect(tester.getRect(button).bottom, lessThan(568 - 260));
      }
    });
  }
}
