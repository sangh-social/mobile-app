import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/domain/repositories/profile_repository.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';

part 'onboarding_state.dart';

/// Age, name and username, which the account needs before anything else opens.
@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._profile, this._session)
    : super(const OnboardingLoading());

  /// How long typing must stop before the username is checked. The server allows
  /// 60 checks a minute.
  @visibleForTesting
  static const typingPause = Duration(milliseconds: 500);

  final ProfileRepository _profile;
  final SessionCubit _session;

  Timer? _pause;

  /// The server has it already, so the age is not sent again.
  bool _ageSaved = false;

  Future<void> load() async {
    emit(const OnboardingLoading());
    final result = await _profile.getMe();
    if (isClosed) return;
    await result.fold((error) async => emit(OnboardingLoadFailed(error)), (
      me,
    ) async {
      // Onboarding may have been finished on another phone.
      if (me.onboarded) return _session.signedIn(onboarded: true);
      _ageSaved = me.ageConfirmed;
      emit(
        OnboardingForm(name: me.name ?? '', handle: '', adult: me.ageConfirmed),
      );
      if (me.handle case final handle?) handleChanged(handle);
    });
  }

  void nameChanged(String name) {
    if (state case final OnboardingForm form when name != form.name) {
      emit(form.copyWith(name: name, nameRefused: false));
    }
  }

  void adultChanged(bool adult) {
    if (state case final OnboardingForm form) emit(form.copyWith(adult: adult));
  }

  void handleChanged(String handle) {
    final form = state;
    if (form is! OnboardingForm || handle == form.handle) return;
    final status = _format(handle);
    emit(form.copyWith(handle: handle, handleStatus: status));
    _pause?.cancel();
    if (status == HandleStatus.checking) {
      _pause = Timer(typingPause, () => unawaited(_check(handle)));
    }
  }

  /// Checks again after a failed check.
  void checkAgain() {
    if (state case final OnboardingForm form
        when form.handleStatus == HandleStatus.checkFailed) {
      emit(form.copyWith(handleStatus: HandleStatus.checking));
      unawaited(_check(form.handle));
    }
  }

  Future<void> save() async {
    final form = state;
    if (form is! OnboardingForm || !form.canContinue) return;
    emit(form.copyWith(saving: true));

    if (!_ageSaved) {
      final age = await _profile.confirmAge();
      if (_left) return;
      if (age.isLeft) return _saveFailed(age.left);
      _ageSaved = true;
    }

    final saved = await _profile.updateProfile(
      name: form.name.trim(),
      handle: form.handle,
    );
    if (_left) return; // or it would sign in again
    if (saved.isLeft) return _saveFailed(saved.left);
    if (!saved.right.onboarded) {
      return _saveFailed(const AppError(ErrorType.unknown));
    }
    await _session.signedIn(onboarded: true);
  }

  /// For someone who signed in with the wrong email. It also works while saving:
  /// whatever the server still answers is then ignored.
  Future<void> useDifferentEmail() async {
    final form = state;
    if (form is! OnboardingForm || form.leaving) return;
    _pause?.cancel();
    emit(form.copyWith(leaving: true));
    await _session.signOut();
  }

  /// The user is on the way out, or gone.
  bool get _left => switch (state) {
    _ when isClosed => true,
    OnboardingForm(:final leaving) => leaving,
    _ => false,
  };

  void _saveFailed(AppError error) {
    final form = state;
    if (form is! OnboardingForm) return;
    final bad = error.badFields;
    emit(switch (error.code) {
      'handle_taken' => form.copyWith(
        saving: false,
        handleStatus: HandleStatus.taken,
      ),
      'invalid_input' when bad.contains('name') || bad.contains('handle') =>
        form.copyWith(
          saving: false,
          nameRefused: bad.contains('name'),
          handleStatus: bad.contains('handle') ? HandleStatus.invalid : null,
        ),
      _ => form.copyWith(saving: false, error: error),
    });
  }

  Future<void> _check(String handle) async {
    final result = await _profile.checkHandle(handle);
    final form = state;
    // The user may have typed on since, and then this answer is out of date.
    if (_left || form is! OnboardingForm || form.handle != handle) return;
    emit(
      result.fold(
        (error) => form.copyWith(
          handleStatus: HandleStatus.checkFailed,
          handleError: error,
        ),
        (answer) => form.copyWith(
          handleStatus: switch (answer) {
            _ when !answer.valid => HandleStatus.invalid,
            _ when answer.available => HandleStatus.available,
            _ => HandleStatus.taken,
          },
        ),
      ),
    );
  }

  /// The server's format rules, so that a wrong one shows while typing.
  static HandleStatus _format(String handle) {
    if (handle.isEmpty) return HandleStatus.empty;
    if (!RegExp(r'^[a-z0-9._]+$').hasMatch(handle)) {
      return HandleStatus.wrongCharacter;
    }
    if (handle.length < 3) return HandleStatus.tooShort;
    if (!RegExp(r'^[a-z0-9_]+(\.[a-z0-9_]+)*$').hasMatch(handle)) {
      return HandleStatus.wrongDots;
    }
    return HandleStatus.checking;
  }

  @override
  Future<void> close() {
    _pause?.cancel();
    return super.close();
  }
}
