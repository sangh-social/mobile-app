import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh_api/sangh_api.dart';

import '../helpers/fake_repositories.dart';

void main() {
  late FakeProfileRepository profile;
  late FakeSessionRepository sessions;
  late SessionCubit session;
  late OnboardingCubit cubit;

  setUp(() {
    profile = FakeProfileRepository();
    sessions = FakeSessionRepository();
    session = SessionCubit(sessions, FakeAppVersionRepository());
    cubit = OnboardingCubit(profile, session);
    addTearDown(session.close);
    addTearDown(cubit.close);
  });

  OnboardingForm form() => cubit.state as OnboardingForm;

  /// Runs with a clock the test moves, from a loaded form.
  void onForm(void Function(FakeAsync time) body) => fakeAsync((time) {
    unawaited(cubit.load());
    time.flushMicrotasks();
    profile.calls.clear();
    body(time);
  });

  void fillIn(FakeAsync time) {
    cubit
      ..nameChanged(' Asha Rao ')
      ..handleChanged('asha.r')
      ..adultChanged(true);
    time.elapse(OnboardingCubit.typingPause);
    profile.calls.clear();
  }

  group('loading', () {
    test('a new account starts empty', () async {
      await cubit.load();
      expect(
        cubit.state,
        const OnboardingForm(name: '', handle: '', adult: false),
      );
    });

    test('what the account has already is filled in', () {
      fakeAsync((time) {
        profile.onGet = () =>
            Right(newUser(name: 'Asha', handle: 'asha.r', ageConfirmed: true));
        unawaited(cubit.load());
        time.elapse(OnboardingCubit.typingPause);
        expect(form().name, 'Asha');
        expect(form().handle, 'asha.r');
        expect(form().canContinue, isTrue);
      });
    });

    test('onboarding finished elsewhere opens the app', () async {
      profile.onGet = () => Right(user());
      await cubit.load();
      expect(session.state, const SessionSignedIn(onboarded: true));
    });

    test('a failure can be repeated', () async {
      const offline = AppError(ErrorType.network);
      profile.onGet = () => const Left(offline);
      await cubit.load();
      expect(cubit.state, const OnboardingLoadFailed(offline));
      profile.onGet = () => Right(newUser());
      await cubit.load();
      expect(cubit.state, isA<OnboardingForm>());
    });
  });

  test('answers after the screen closed are ignored', () async {
    Future<void> closeDuring<T>(
      OnboardingCubit cubit,
      Future<void> Function() call,
      Completer<Either<AppError, T>> answer,
      T value,
    ) async {
      final done = call();
      await pumpEventQueue();
      await cubit.close();
      answer.complete(Right(value));
      await done; // emitting would throw
    }

    final me = Completer<Either<AppError, Me>>();
    profile.onGet = () => me.future;
    final loading = OnboardingCubit(profile, session);
    await closeDuring(loading, loading.load, me, newUser());

    Future<OnboardingCubit> filledIn() async {
      profile
        ..onGet = (() => Right(newUser(name: 'Asha', handle: 'asha.r')))
        ..onCheck = (_) => Right(handle(available: true));
      final cubit = OnboardingCubit(profile, session);
      await cubit.load();
      await Future<void>.delayed(OnboardingCubit.typingPause * 1.1);
      return cubit..adultChanged(true);
    }

    final age = Completer<Either<AppError, Me>>();
    profile.onConfirmAge = () => age.future;
    final saving = await filledIn();
    await closeDuring(saving, saving.save, age, newUser());
    expect(profile.calls.last, 'age');

    final check = Completer<Either<AppError, HandleAvailability>>();
    final checking = await filledIn();
    profile.onCheck = (_) => check.future;
    checking.handleChanged('asha.rao');
    await closeDuring(
      checking,
      () => Future<void>.delayed(OnboardingCubit.typingPause * 1.1),
      check,
      handle(available: true),
    );
  });

  test('the name is never printed', () {
    expect(
      '${const OnboardingForm(name: 'Asha', handle: 'asha.r', adult: true)}',
      isNot(contains(RegExp('asha', caseSensitive: false))),
    );
  });

  group('username', () {
    test('a wrong format is found without the server', () {
      onForm((time) {
        for (final (handle, status) in [
          ('ab', HandleStatus.tooShort),
          ('asha-r', HandleStatus.wrongCharacter),
          ('é', HandleStatus.wrongCharacter),
          ('.asha', HandleStatus.wrongDots),
          ('asha.', HandleStatus.wrongDots),
          ('as..ha', HandleStatus.wrongDots),
          ('', HandleStatus.empty),
        ]) {
          cubit.handleChanged(handle);
          time.elapse(OnboardingCubit.typingPause);
          expect(form().handleStatus, status, reason: handle);
        }
        expect(profile.calls, isEmpty);
      });
    });

    test('is checked once, after typing stops', () {
      onForm((time) {
        for (final typed in ['ash', 'asha', 'asha.r']) {
          cubit.handleChanged(typed);
          time.elapse(const Duration(milliseconds: 100));
        }
        expect(form().handleStatus, HandleStatus.checking);
        expect(profile.calls, isEmpty);
        time.elapse(OnboardingCubit.typingPause);
        expect(profile.calls, ['check asha.r']);
        expect(form().handleStatus, HandleStatus.available);
      });
    });

    test('an out-of-date answer is ignored', () {
      onForm((time) {
        final slow = Completer<Either<AppError, HandleAvailability>>();
        profile.onCheck = (typed) =>
            typed == 'asha' ? slow.future : Right(handle(available: false));
        cubit.handleChanged('asha');
        time.elapse(OnboardingCubit.typingPause);
        cubit.handleChanged('asha.r');
        time.elapse(OnboardingCubit.typingPause);
        slow.complete(Right(handle(available: true)));
        time.flushMicrotasks();
        expect(form().handleStatus, HandleStatus.taken);
      });
    });

    test('the answer of the server decides', () {
      onForm((time) {
        for (final (answer, status) in [
          (handle(available: false), HandleStatus.taken), // or reserved
          (handle(available: false, valid: false), HandleStatus.invalid),
          (handle(available: true), HandleStatus.available),
        ]) {
          profile.onCheck = (_) => Right(answer);
          cubit
            ..handleChanged('')
            ..handleChanged('asha');
          time.elapse(OnboardingCubit.typingPause);
          expect(form().handleStatus, status);
        }
      });
    });

    test('a failed check says why and can be repeated', () {
      onForm((time) {
        const offline = AppError(ErrorType.network);
        profile.onCheck = (_) => const Left(offline);
        cubit.handleChanged('asha');
        time.elapse(OnboardingCubit.typingPause);
        expect(form().handleStatus, HandleStatus.checkFailed);
        cubit.nameChanged('Asha'); // must not lose the reason
        expect(form().handleError, offline);

        profile.onCheck = (_) => Right(handle(available: true));
        cubit.checkAgain();
        time.flushMicrotasks();
        expect(form().handleStatus, HandleStatus.available);
        expect(form().handleError, isNull);
      });
    });
  });

  group('saving', () {
    test('needs a name, a free username and the box', () {
      onForm((time) {
        fillIn(time);
        expect(form().canContinue, isTrue);
        cubit.adultChanged(false);
        expect(form().canContinue, isFalse);
        cubit
          ..adultChanged(true)
          ..nameChanged('  ');
        expect(form().canContinue, isFalse);
        cubit.nameChanged('a' * 61);
        expect(form().canContinue, isFalse);
        cubit.nameChanged('a' * 60);
        expect(form().canContinue, isTrue);
        cubit.handleChanged('asha.rao');
        expect(form().canContinue, isFalse);
        unawaited(cubit.save());
        expect(profile.calls, isEmpty);
      });
    });

    test('sends the age, then the rest, and opens the app', () {
      onForm((time) {
        fillIn(time);
        unawaited(cubit.save());
        expect(form().saving, isTrue);
        time.flushMicrotasks();
        expect(profile.calls, ['age', 'update Asha Rao asha.r']);
        expect(session.state, const SessionSignedIn(onboarded: true));
      });
    });

    test('works again when only the age was saved', () {
      onForm((time) {
        fillIn(time);
        const offline = AppError(ErrorType.network);
        profile.onUpdate = () => const Left(offline);
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(form().error, offline);
        expect(form().canContinue, isTrue);
        expect(session.state, const SessionSignedOut());

        profile.onUpdate = () => Right(user());
        profile.calls.clear();
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(profile.calls, ['update Asha Rao asha.r']);
        expect(session.state, const SessionSignedIn(onboarded: true));
      });
    });

    test('a double tap saves once', () {
      onForm((time) {
        fillIn(time);
        unawaited(cubit.save());
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(profile.calls, ['age', 'update Asha Rao asha.r']);
      });
    });

    test('an age the server has already is not sent again', () {
      profile.onGet = () => Right(newUser(ageConfirmed: true));
      onForm((time) {
        fillIn(time);
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(profile.calls, ['update Asha Rao asha.r']);
      });
    });

    test('the app stays closed if the server says onboarding is not done', () {
      onForm((time) {
        fillIn(time);
        profile.onUpdate = () => Right(newUser(name: 'Asha Rao'));
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(form().error, const AppError(ErrorType.unknown));
        expect(form().canContinue, isTrue);
        expect(session.state, const SessionSignedOut());
      });
    });

    test('nothing else is sent when the age could not be saved', () {
      onForm((time) {
        fillIn(time);
        profile.onConfirmAge = () => const Left(AppError(ErrorType.network));
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(profile.calls, ['age']);
        expect(form().canContinue, isTrue);
      });
    });

    test('a username taken meanwhile shows at the field', () {
      onForm((time) {
        fillIn(time);
        profile.onUpdate = () => Left(apiFailure('handle_taken'));
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(form().handleStatus, HandleStatus.taken);
        expect(form().error, isNull);
        expect(form().saving, isFalse);
      });
    });

    test('a name the server refuses shows at the field', () {
      onForm((time) {
        fillIn(time);
        profile.onUpdate = () =>
            Left(apiFailure('invalid_input', fields: ['name']));
        unawaited(cubit.save());
        time.flushMicrotasks();
        expect(form().nameRefused, isTrue);
        expect(form().handleStatus, HandleStatus.available);
        cubit.nameChanged('Asha');
        expect(form().canContinue, isTrue);
      });
    });
  });

  group('using a different email', () {
    /// Signs out with a slow server, while [running] goes on.
    void leave(FakeAsync time, {void Function()? running}) {
      final logout = Completer<void>();
      sessions.onSignOut = () => logout.future;
      unawaited(session.signedIn(onboarded: false));
      time.flushMicrotasks();
      unawaited(cubit.useDifferentEmail());
      unawaited(cubit.useDifferentEmail()); // a double tap
      time.flushMicrotasks();
      expect(form().leaving, isTrue);
      expect(form().canContinue, isFalse);
      running?.call();
      time.elapse(const Duration(seconds: 1));
      logout.complete();
      time.flushMicrotasks();
      expect(sessions.signOuts, 1);
      expect(session.state, const SessionSignedOut());
      expect(sessions.onboarded.right, isFalse);
    }

    test('signs out once', () => onForm(leave));

    for (final (name, answer) in [
      ('succeeds', Right<AppError, Me>(user())),
      ('fails', const Left<AppError, Me>(AppError(ErrorType.network))),
    ]) {
      test('a save that $name meanwhile changes nothing', () {
        onForm((time) {
          fillIn(time);
          final update = Completer<Either<AppError, Me>>();
          profile.onUpdate = () => update.future;
          unawaited(cubit.save());
          time.flushMicrotasks();
          final states = <SessionState>[];
          final listening = session.stream.listen(states.add);
          leave(time, running: () => update.complete(answer));
          expect(form().error, isNull);
          expect(
            states,
            isNot(contains(const SessionSignedIn(onboarded: true))),
          );
          unawaited(listening.cancel());
        });
      });
    }

    test('the username is not claimed once the user leaves', () {
      onForm((time) {
        fillIn(time);
        final age = Completer<Either<AppError, Me>>();
        profile.onConfirmAge = () => age.future;
        unawaited(cubit.save());
        time.flushMicrotasks();
        leave(time, running: () => age.complete(Right(newUser())));
        expect(profile.calls, ['age']);
      });
    });

    test('a waiting username check is not sent', () {
      onForm((time) {
        cubit.handleChanged('asha.r');
        leave(time);
        expect(profile.calls, isEmpty);
      });
    });
  });
}
