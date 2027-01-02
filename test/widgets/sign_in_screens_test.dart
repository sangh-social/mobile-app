import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/code_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/email_cubit.dart';
import 'package:sangh/presentation/screens/sign_in/code_screen.dart';
import 'package:sangh/presentation/screens/sign_in/email_screen.dart';
import 'package:sangh/presentation/screens/sign_in/widgets/code_field.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUpAll(loadFonts);
  setUp(() => auth = FakeAuthRepository());

  Future<void> pumpEmail(WidgetTester tester) => tester.pumpWidget(
    testApp(
      BlocProvider(create: (_) => EmailCubit(auth), child: const EmailScreen()),
    ),
  );

  Future<void> pumpCode(WidgetTester tester) {
    final session = SessionCubit(
      FakeSessionRepository(),
      FakeAppVersionRepository(),
    );
    addTearDown(session.close);
    return tester.pumpWidget(
      testApp(
        BlocProvider(
          create: (_) => CodeCubit(auth, session, 'asha@example.com'),
          child: const CodeScreen(),
        ),
      ),
    );
  }

  group('email', () {
    Future<void> send(WidgetTester tester, String email) async {
      await tester.enterText(find.byType(TextField), email);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
    }

    testWidgets('a typing mistake shows under the field until corrected', (
      tester,
    ) async {
      await pumpEmail(tester);
      await send(tester, 'asha');
      expect(find.textContaining('Enter an email address'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'asha@');
      await tester.pump();
      expect(find.textContaining('Enter an email address'), findsNothing);
    });

    testWidgets('the button shows that it is working', (tester) async {
      auth.onSend = () => Completer<Either<AppError, void>>().future;
      await pumpEmail(tester);
      await send(tester, 'asha@example.com');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse,
      );
    });

    final failures = {
      const AppError(ErrorType.network): 'internet connection',
      apiFailure('service_unavailable'): "couldn't send your code",
      apiFailure('rate_limited', retryAfter: const Duration(seconds: 20)):
          'in 20 seconds',
    };
    for (final MapEntry(key: error, value: text) in failures.entries) {
      testWidgets('${error.code ?? 'no network'} keeps the address', (
        tester,
      ) async {
        auth.onSend = () => Left(error);
        await pumpEmail(tester);
        await send(tester, 'asha@example.com');
        await tester.pump();
        expect(find.textContaining(text), findsOneWidget);
        expect(find.text('asha@example.com'), findsOneWidget);
        await tester.tap(find.byType(FilledButton));
        await tester.pump();
        expect(auth.sentTo, hasLength(2));
      });
    }
  });

  testWidgets('a failed send does not open the keyboard again', (tester) async {
    auth.onSend = () => slowly(const Left(AppError(ErrorType.network)));
    await pumpEmail(tester);
    await tester.enterText(find.byType(TextField), 'asha@example.com');
    tester.testTextInput.hide(); // as the back gesture does
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.textContaining('internet connection'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  group('code', () {
    testWidgets('after a wrong code the keyboard is there to type again', (
      tester,
    ) async {
      auth.onVerify = () => slowly(Left(apiFailure('invalid_code')));
      await pumpCode(tester);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('a failed resend does not open the keyboard again', (
      tester,
    ) async {
      auth.onSend = () => slowly(const Left(AppError(ErrorType.network)));
      await pumpCode(tester);
      await tester.pump(const Duration(seconds: 30));
      tester.testTextInput.hide();
      await tester.tap(find.text('Resend code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(find.textContaining('internet connection'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('continues by itself after the sixth digit', (tester) async {
      auth.onVerify = () => Left(apiFailure('invalid_code'));
      await pumpCode(tester);
      await tester.enterText(find.byType(TextField), '12345');
      await tester.pump();
      expect(auth.codes, isEmpty);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      expect(auth.codes, ['123456']);
      expect(find.textContaining("That code didn't work"), findsOneWidget);
    });

    testWidgets('offers the field for a code the phone can fill in', (
      tester,
    ) async {
      await pumpCode(tester);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofillHints, [AutofillHints.oneTimeCode]);
      expect(field.keyboardType, TextInputType.number);
      expect(field.autofocus, isTrue);
    });

    testWidgets('a code can be pasted', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': ' 123 456\n'},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      await pumpCode(tester);
      await tester.longPress(find.byType(CodeField));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paste'));
      await tester.pump();
      expect(auth.codes, ['123456']);
    });

    final failures = {
      const AppError(ErrorType.network): 'internet connection',
      apiFailure('rate_limited', retryAfter: const Duration(minutes: 3)):
          'in 3 minutes',
    };
    for (final MapEntry(key: error, value: text) in failures.entries) {
      testWidgets('${error.code ?? 'no network'} can be tried again', (
        tester,
      ) async {
        auth.onVerify = () => Left(error);
        await pumpCode(tester);
        await tester.enterText(find.byType(TextField), '123456');
        await tester.pump();
        expect(find.textContaining(text), findsOneWidget);
        await tester.tap(find.text('Try again'));
        await tester.pump();
        expect(auth.codes, ['123456', '123456']);
      });
    }

    testWidgets('a suspended account is told so, and cannot retry', (
      tester,
    ) async {
      auth.onVerify = () => Left(apiFailure('account_suspended'));
      await pumpCode(tester);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      expect(find.textContaining('suspended'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a new code can be asked for after 30 seconds', (tester) async {
      await pumpCode(tester);
      await tester.enterText(find.byType(TextField), '12');
      await tester.pump();
      expect(find.text('Resend code in 0:30'), findsOneWidget);
      await tester.pump(const Duration(seconds: 21));
      expect(find.text('Resend code in 0:09'), findsOneWidget);
      await tester.tap(find.byType(OutlinedButton));
      expect(auth.sentTo, isEmpty);

      await tester.pump(const Duration(seconds: 9));
      await tester.tap(find.text('Resend code'));
      await tester.pump();
      await tester.pump();
      expect(auth.sentTo, ['asha@example.com']);
      expect(find.text('Resend code in 0:30'), findsOneWidget);
      // The digits belonged to the old code.
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('a new code that was not sent says so', (tester) async {
      auth.onSend = () => Left(apiFailure('service_unavailable'));
      await pumpCode(tester);
      await tester.pump(const Duration(seconds: 30));
      await tester.tap(find.text('Resend code'));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining("couldn't send your code"), findsOneWidget);
      // Nothing covers the other ways on.
      expect(find.text('Resend code').hitTestable(), findsOneWidget);
      expect(find.text('Use a different email').hitTestable(), findsOneWidget);
    });

    testWidgets('screen readers get one labelled field', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCode(tester);
      expect(find.bySemanticsLabel('6-digit code'), findsOneWidget);
      handle.dispose();
    });
  });

  test('the new digits win when there are more than six', () {
    for (final (before, after, result) in [
      ('', '123 456', '123456'),
      ('12', '12x', '12'),
      ('12', '12987654', '987654'), // pasted over a few typed digits
      ('123456', '1234567', '7'), // typing again after a wrong code
      ('123456', '12345', '12345'),
      ('', '12345678', '123456'),
      ('', '०१२३४५', '012345'), // Devanagari
      ('', '௧௨௩', '123'), // Tamil
      ('', '０９８７６５', '098765'), // full-width
      ('', '۱۲۳۴۵۶', '123456'), // Persian and Urdu
      ('12', '12३', '123'), // mixed
      ('', 'a½²', ''),
    ]) {
      final value = CodeFormatter().formatEditUpdate(
        TextEditingValue(text: before),
        TextEditingValue(text: after),
      );
      expect(value.text, result, reason: '"$before" to "$after"');
      expect(value.selection.end, result.length);
    }
  });
}
