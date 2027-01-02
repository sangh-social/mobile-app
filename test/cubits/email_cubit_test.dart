import 'package:bloc_test/bloc_test.dart';
import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/presentation/cubits/sign_in/email_cubit.dart';

import '../helpers/fake_repositories.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());

  blocTest<EmailCubit, EmailState>(
    'sends a code to the address, without the spaces around it',
    build: () => EmailCubit(auth),
    act: (cubit) => cubit.send('  asha@example.com '),
    expect: () => const [EmailSending(), EmailSent('asha@example.com')],
    verify: (_) => expect(auth.sentTo, ['asha@example.com']),
  );

  for (final typed in ['', 'asha', 'asha@example', 'a b@example.com']) {
    blocTest<EmailCubit, EmailState>(
      'refuses "$typed" without asking the server',
      build: () => EmailCubit(auth),
      act: (cubit) => cubit
        ..send(typed)
        ..edited(),
      expect: () => const [EmailInvalid(), EmailEditing()],
      verify: (_) => expect(auth.sentTo, isEmpty),
    );
  }

  final invalid = apiFailure('invalid_input', fields: ['email']);
  final tooMany = apiFailure(
    'rate_limited',
    retryAfter: const Duration(seconds: 20),
  );
  const offline = AppError(ErrorType.network);
  for (final (error, state) in [
    (invalid, const EmailInvalid()),
    (tooMany, EmailFailed(tooMany)),
    (offline, const EmailFailed(offline)),
  ]) {
    blocTest<EmailCubit, EmailState>(
      'after ${error.code ?? 'no answer'} the user can correct or try again',
      setUp: () => auth.onSend = () => Left(error),
      build: () => EmailCubit(auth),
      act: (cubit) => cubit.send('asha@example.com'),
      expect: () => [const EmailSending(), state],
    );
  }

  blocTest<EmailCubit, EmailState>(
    'a double tap sends one code',
    build: () => EmailCubit(auth),
    act: (cubit) => cubit
      ..send('asha@example.com')
      ..send('asha@example.com'),
    verify: (_) => expect(auth.sentTo, hasLength(1)),
  );
}
