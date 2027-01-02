import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/key_screens.dart';
import '../helpers/test_app.dart';

/// Compares each screen with its picture in `images/`. After a wanted change, run
/// `make goldens` and look at the new pictures before you commit them.
void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: open) in keyScreens.entries) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$name, ${brightness.name}',
        (tester) async {
          setPhone(tester, const Size(390, 844));
          await open(tester, brightness);
          await tester.pump(const Duration(milliseconds: 500));
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('images/${name}_${brightness.name}.png'),
          );
        },
        // Other systems draw text a little differently, and CI runs on Linux.
        skip: !Platform.isLinux,
      );
    }
  }
}
