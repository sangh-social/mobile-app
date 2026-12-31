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
    expect: () => const [SessionSignedIn()],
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
    seed: () => const SessionSignedIn(),
    act: (_) => session.controller.add(SessionEvent.ended),
    expect: () => const [SessionSignedOut()],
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
