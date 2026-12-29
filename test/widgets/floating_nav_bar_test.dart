import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/gen/fonts.gen.dart';
import 'package:sangh/presentation/screens/widgets/floating_nav_bar.dart';
import 'package:sangh/presentation/themes/app_themes.dart';

void main() {
  const labels = ['Feed', 'Groups', 'Search', 'Notifications'];

  // Tests draw text as square boxes unless the real font is loaded.
  setUpAll(() async {
    final loader = FontLoader(FontFamily.poppins)
      ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'));
    await loader.load();
  });

  Widget bar({int current = 0, ValueChanged<int>? onSelected}) => MaterialApp(
    theme: AppThemes.light,
    home: Scaffold(
      bottomNavigationBar: FloatingNavBar(
        currentIndex: current,
        onSelected: onSelected ?? (_) {},
        items: [
          for (final label in labels)
            FloatingNavBarItem(icon: Assets.icons.feed, label: label),
        ],
      ),
    ),
  );

  testWidgets('screen readers get every label and the open tab', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(bar(current: 2));
    for (final (index, label) in labels.indexed) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(
          label: label,
          isButton: true,
          hasTapAction: true,
          hasSelectedState: true,
          isSelected: index == 2,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('reports the tapped tab', (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(bar(onSelected: tapped.add));
    for (final label in labels) {
      await tester.tap(find.bySemanticsLabel(label));
    }
    expect(tapped, [0, 1, 2, 3]);
  });

  for (final width in [320.0, 360.0, 412.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('fits ${width.toInt()} dp at text scale $scale', (
        tester,
      ) async {
        tester.view
          ..physicalSize = Size(width, 800)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        // The longest label. An overflow fails the test by itself.
        await tester.pumpWidget(bar(current: 3));
        for (final label in labels) {
          final size = tester.getSize(find.bySemanticsLabel(label));
          expect(size.width, greaterThanOrEqualTo(48), reason: label);
          expect(size.height, greaterThanOrEqualTo(48), reason: label);
        }
      });
    }
  }
}
