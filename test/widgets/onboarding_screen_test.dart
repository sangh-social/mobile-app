import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:sangh/presentation/screens/onboarding/widgets/details_form.dart';
import 'package:sangh/presentation/utils/initials.dart';
import 'package:sangh_api/sangh_api.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_app.dart';

void main() {
  late FakeProfileRepository profile;

  setUpAll(loadFonts);
  setUp(() => profile = FakeProfileRepository());

  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    final session = SessionCubit(
      FakeSessionRepository(),
      FakeAppVersionRepository(),
    );
    addTearDown(session.close);
    setPhone(tester, size);
    await tester.pumpWidget(
      testApp(
        BlocProvider(
          create: (_) => OnboardingCubit(profile, session)..load(),
          child: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  Finder field(String label) => find.descendant(
    of: find.bySemanticsLabel(label),
    matching: find.byType(TextField),
  );

  Future<void> typeHandle(WidgetTester tester, String handle) async {
    await tester.enterText(find.byType(TextField).last, handle);
    await tester.pump(OnboardingCubit.typingPause);
    await tester.pump();
  }

  bool canContinue(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled;

  testWidgets('shows that it is loading', (tester) async {
    profile.onGet = () => Completer<Either<AppError, Me>>().future;
    await pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a failed load can be repeated', (tester) async {
    profile.onGet = () => const Left(AppError(ErrorType.network));
    await pumpScreen(tester);
    expect(find.textContaining('internet connection'), findsOneWidget);
    profile.onGet = () => Right(newUser(name: 'Asha Rao'));
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(field('Your name'), findsOneWidget);
    // In the field and on the card.
    expect(find.text('Asha Rao'), findsNWidgets(2));
    expect(find.text('AR'), findsOneWidget);
  });

  testWidgets('Continue works once everything is right', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Enter your name.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Asha Rao');
    await typeHandle(tester, 'Asha.R');
    expect(find.textContaining('@asha.r is available'), findsOneWidget);
    expect(find.text('@asha.r'), findsOneWidget);
    expect(canContinue(tester), isFalse);
    await tester.tap(find.text("I'm 18 or older"));
    await tester.pump();
    expect(canContinue(tester), isTrue);

    final answer = Completer<Either<AppError, Me>>();
    profile.onConfirmAge = () => answer.future;
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    answer.complete(const Left(AppError(ErrorType.network)));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('internet connection'), findsOneWidget);
    // The message is clear of the button, which works again at once.
    profile.calls.clear();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(profile.calls, contains('age'));
  });

  group('after a failed save', () {
    /// Fills in the form, closes the keyboard as the back gesture does, and taps
    /// Continue. The field keeps the focus.
    Future<void> save(WidgetTester tester, Size size) async {
      await pumpScreen(tester, size: size);
      await tester.enterText(find.byType(TextField).first, 'Asha Rao');
      await typeHandle(tester, 'asha.r');
      tester.testTextInput.hide();
      for (final target in [
        find.text("I'm 18 or older"),
        find.byType(FilledButton),
      ]) {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    }

    testWidgets('the keyboard stays closed', (tester) async {
      profile.onConfirmAge = () =>
          slowly(const Left(AppError(ErrorType.network)));
      await save(tester, const Size(390, 844));
      expect(find.textContaining('internet').hitTestable(), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    for (final (error, text) in [
      (apiFailure('handle_taken'), '@asha.r is taken. Try another.'),
      (
        apiFailure('invalid_input', fields: ['name']),
        "This name can't be used. Try another.",
      ),
    ]) {
      testWidgets('a small phone scrolls to "$text"', (tester) async {
        profile.onUpdate = () => slowly(Left(error));
        await save(tester, const Size(320, 480));
        expect(find.text(text).hitTestable(), findsOneWidget);
        expect(tester.testTextInput.isVisible, isFalse);
      });
    }
  });

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    testWidgets('the way out is clear of Continue at $size, text x$scale', (
      tester,
    ) async {
      await pumpScreen(tester);
      setPhone(tester, size, textScale: scale);
      await tester.pumpAndSettle();
      final way = find.widgetWithText(TextButton, 'Use a different email');
      await tester.ensureVisible(way);
      await tester.pumpAndSettle();
      expect(way.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(way).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(FilledButton)).bottom + 12,
        ),
      );
      expect(tester.getSize(way).height, greaterThanOrEqualTo(48));
      await tester.tap(way);
      await tester.pump();
      // One tap is enough; the phone may wait a moment for the server.
      expect(tester.widget<TextButton>(way).enabled, isFalse);
    });
  }

  testWidgets('says what is wrong with a username', (tester) async {
    await pumpScreen(tester);
    for (final (typed, text) in [
      ('ab', 'At least 3 characters.'),
      ('asha-r', 'Only letters, numbers, dots and underscores.'),
      ('asha.', 'Use single dots, and not at the start or end.'),
    ]) {
      await typeHandle(tester, typed);
      expect(find.text(text), findsOneWidget, reason: typed);
    }
    profile.onCheck = (_) => Right(handle(available: false));
    await typeHandle(tester, 'support');
    expect(find.text('@support is taken. Try another.'), findsOneWidget);
  });

  testWidgets('a failed username check has a button to repeat it', (
    tester,
  ) async {
    await pumpScreen(tester);
    profile.onCheck = (_) => const Left(AppError(ErrorType.network));
    await typeHandle(tester, 'asha');
    expect(find.textContaining('internet connection'), findsOneWidget);
    profile.onCheck = (_) => Right(handle(available: true));
    await tester.tap(find.byTooltip('Check again'));
    await tester.pump();
    expect(find.textContaining('@asha is available'), findsOneWidget);
  });

  testWidgets('a name that is too long says so', (tester) async {
    await pumpScreen(tester);
    await tester.enterText(find.byType(TextField).first, 'a' * 61);
    await tester.pump();
    expect(find.text('Use at most 60 characters.'), findsOneWidget);
  });

  testWidgets('screen readers get the box as a checkbox', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);
    final box = find.bySemanticsLabel("I'm 18 or older");
    expect(
      tester.getSemantics(box),
      isSemantics(
        hasCheckedState: true,
        isChecked: false,
        hasTapAction: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    expect(tester.getSize(box).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  test('a username is lowercase and has no spaces as typed', () {
    final value = HandleFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: 'As ha.R',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    expect(value.text, 'asha.r');
    expect(value.selection.end, 3);
  });

  test('initials', () {
    for (final (name, initials) in [
      ('', '?'),
      ('  asha ', 'A'),
      ('Asha Devi Rao', 'AD'),
      ('e\u0301lodie', 'E\u0301'),
      ('प्रिया शर्मा', 'प्रिश'),
    ]) {
      expect(initialsOf(name), initials, reason: name);
    }
  });
}
