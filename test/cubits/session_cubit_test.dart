import 'package:bloc_test/bloc_test.dart';
import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/domain/utils/session_event.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';

import '../helpers/fake_repositories.dart';

void main() {
  late FakeSessionRepository session;
  late FakeAppVersionRepository version;

  setUp(() {
    session = FakeSessionRepository();
    version = FakeAppVersionRepository();
  });

  SessionCubit build() => SessionCubit(session, version);

  blocTest<SessionCubit, SessionState>(
    'a saved session signs the user in',
    setUp: () => session.saved = const Right(true),
    build: build,
    act: (cubit) => cubit.restore(),
    expect: () => const [SessionSignedIn(onboarded: false)],
  );

  blocTest<SessionCubit, SessionState>(
    'a saved session remembers that onboarding is done',
    setUp: () => session
      ..saved = const Right(true)
      ..onboarded = const Right(true),
    build: build,
    act: (cubit) => cubit.restore(),
    expect: () => const [SessionSignedIn(onboarded: true)],
  );

  blocTest<SessionCubit, SessionState>(
    'when the onboarded flag cannot be read, onboarding asks the server',
    setUp: () => session
      ..saved = const Right(true)
      ..onboarded = const Left(AppError(ErrorType.storage)),
    build: build,
    act: (cubit) => cubit.restore(),
    expect: () => const [SessionSignedIn(onboarded: false)],
  );

  blocTest<SessionCubit, SessionState>(
    'onboarding that is still required does nothing for someone signed out',
    build: build,
    act: (_) => session.controller.add(SessionEvent.onboardingRequired),
    expect: () => const <SessionState>[],
  );

  blocTest<SessionCubit, SessionState>(
    'the next session can be sent back to onboarding too',
    build: build,
    act: (cubit) async {
      for (var i = 0; i < 2; i++) {
        await cubit.signedIn(onboarded: true);
        session.controller.add(SessionEvent.onboardingRequired);
        await pumpEventQueue();
        session.controller.add(SessionEvent.ended);
        await pumpEventQueue();
      }
    },
    expect: () => [
      for (var i = 0; i < 2; i++) ...[
        const SessionSignedIn(onboarded: true),
        const SessionSignedIn(onboarded: false),
        const SessionSignedOut(),
      ],
    ],
  );

  blocTest<SessionCubit, SessionState>(
    'signing in is saved for the next start',
    build: build,
    act: (cubit) => cubit.signedIn(onboarded: true),
    expect: () => const [SessionSignedIn(onboarded: true)],
    verify: (_) => expect(session.onboarded.right, isTrue),
  );

  blocTest<SessionCubit, SessionState>(
    'without a readable session the user is signed out',
    setUp: () => session.saved = const Left(AppError(ErrorType.storage)),
    build: build,
    act: (cubit) => cubit.restore(),
    verify: (cubit) => expect(cubit.state, const SessionSignedOut()),
  );

  blocTest<SessionCubit, SessionState>(
    'the server can end the session',
    build: build,
    setUp: () => session.onboarded = const Right(true),
    seed: () => const SessionSignedIn(onboarded: true),
    act: (_) => session.controller.add(SessionEvent.ended),
    expect: () => const [SessionSignedOut()],
    verify: (_) => expect(session.onboarded.right, isFalse),
  );

  blocTest<SessionCubit, SessionState>(
    'a required update stays, whatever happens next',
    setUp: () => session.saved = const Right(true),
    build: build,
    act: (cubit) async {
      session.controller.add(SessionEvent.updateRequired);
      await pumpEventQueue();
      session.controller.add(SessionEvent.ended);
      await cubit.restore();
    },
    expect: () => const [SessionUpdateRequired()],
  );

  blocTest<SessionCubit, SessionState>(
    'a version below the minimum requires an update',
    setUp: () => version.updateRequired = const Right(true),
    build: build,
    act: (cubit) => cubit.checkVersion(),
    expect: () => const [SessionUpdateRequired()],
  );

  blocTest<SessionCubit, SessionState>(
    'a failed version check blocks nobody',
    setUp: () =>
        version.updateRequired = const Left(AppError(ErrorType.network)),
    build: build,
    act: (cubit) => cubit.checkVersion(),
    expect: () => const <SessionState>[],
  );
}
