import 'dart:async';

import 'package:clock/clock.dart';
import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/code_cubit.dart';
import 'package:sangh_api/sangh_api.dart';

import '../helpers/fake_repositories.dart';

void main() {
  final now = DateTime(2027);
  late FakeAuthRepository auth;
  late SessionCubit session;
  late CodeCubit cubit;

  setUp(() {
    auth = FakeAuthRepository();
    session = SessionCubit(FakeSessionRepository(), FakeAppVersionRepository());
    cubit = withClock(
      Clock.fixed(now),
      () => CodeCubit(auth, session, 'asha@example.com'),
    );
    addTearDown(session.close);
    addTearDown(cubit.close);
  });

  DateTime after(int seconds) => now.add(Duration(seconds: seconds));

  for (final onboarded in [true, false]) {
    test('the right code signs in, onboarded: $onboarded', () async {
      auth.onVerify = () => Right(signedIn(onboarded: onboarded));
      await cubit.verify('123456');
      expect(auth.codes, ['123456']);
      expect(cubit.state, CodeAccepted(after(30), restored: false));
      expect(session.state, SessionSignedIn(onboarded: onboarded));
    });
  }

  test('a restored account is welcomed back', () async {
    auth.onVerify = () => Right(signedIn(restored: true));
    await cubit.verify('123456');
    expect(cubit.state, CodeAccepted(after(30), restored: true));
  });

  test('a wrong code can be corrected', () async {
    auth.onVerify = () => Left(apiFailure('invalid_code'));
    await cubit.verify('123456');
    expect(cubit.state, CodeWrong(after(30)));
    expect(session.state, const SessionSignedOut());
    cubit.edited();
    expect(cubit.state, CodeEntry(after(30)));
  });

  for (final error in [
    const AppError(ErrorType.network),
    apiFailure('account_suspended'),
    apiFailure('rate_limited', retryAfter: const Duration(minutes: 5)),
  ]) {
    test('${error.code ?? 'no answer'} is not called a wrong code', () async {
      auth.onVerify = () => Left(error);
      await cubit.verify('123456');
      expect(cubit.state, CodeFailed(after(30), error));
    });
  }

  test('checks one code at a time', () async {
    final answer = Completer<Either<AppError, SignInResponse>>();
    auth.onVerify = () => answer.future;
    final first = cubit.verify('123456');
    await cubit.verify('123456');
    await cubit.resend();
    answer.complete(Left(apiFailure('invalid_code')));
    await first;
    expect(auth.codes, hasLength(1));
    expect(auth.sentTo, isEmpty);
  });

  test('a new code starts the countdown again', () async {
    await withClock(Clock.fixed(after(40)), cubit.resend);
    expect(auth.sentTo, ['asha@example.com']);
    expect(cubit.state, CodeEntry(after(70)));
  });

  test('too many codes: the countdown follows the server', () async {
    final error = apiFailure(
      'rate_limited',
      retryAfter: const Duration(minutes: 20),
    );
    auth.onSend = () => Left(error);
    await withClock(Clock.fixed(after(30)), cubit.resend);
    expect(cubit.state, CodeResendFailed(after(30 + 1200), error));
  });

  test('a code that was not sent can be asked for again at once', () async {
    final error = apiFailure('service_unavailable');
    auth.onSend = () => Left(error);
    await withClock(Clock.fixed(after(30)), cubit.resend);
    expect(cubit.state, CodeResendFailed(after(30), error));
  });

  test('an answer after going back still signs in', () async {
    final answer = Completer<Either<AppError, SignInResponse>>();
    auth.onVerify = () => answer.future;
    final done = cubit.verify('123456');
    await cubit.close();
    answer.complete(Right(signedIn()));
    await done;
    expect(session.state, const SessionSignedIn(onboarded: true));
  });
}
