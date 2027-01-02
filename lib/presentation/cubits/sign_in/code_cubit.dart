import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/domain/repositories/auth_repository.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';

part 'code_state.dart';

/// Second step of signing in: checks the code sent to [email].
@injectable
class CodeCubit extends Cubit<CodeState> {
  CodeCubit(this._auth, this._session, @factoryParam this.email)
    : super(CodeEntry(_resendAfter(_resendWait)));

  /// The server refuses a new code any sooner.
  static const _resendWait = Duration(seconds: 30);

  final AuthRepository _auth;
  final SessionCubit _session;
  final String email;

  static DateTime _resendAfter(Duration wait) => clock.now().add(wait);

  Future<void> verify(String code) async {
    if (_busy) return;
    emit(CodeChecking(state.resendAt));
    final result = await _auth.verifyCode(email, code);
    await result.fold(
      (error) async => _show(
        error.code == 'invalid_code'
            ? CodeWrong(state.resendAt)
            : CodeFailed(state.resendAt, error),
      ),
      (signIn) {
        // First, so that the welcome message is there when the screen changes.
        _show(CodeAccepted(state.resendAt, restored: signIn.restored));
        return _session.signedIn(onboarded: signIn.user.onboarded);
      },
    );
  }

  Future<void> resend() async {
    if (_busy) return;
    emit(CodeResending(state.resendAt));
    final result = await _auth.sendCode(email);
    _show(
      result.fold(
        (error) => CodeResendFailed(
          _resendAfter(error.retryAfter ?? Duration.zero),
          error,
        ),
        (_) => CodeEntry(_resendAfter(_resendWait)),
      ),
    );
  }

  /// Takes the message away once the user starts to correct the code.
  void edited() {
    if (!_busy && state is! CodeEntry) emit(CodeEntry(state.resendAt));
  }

  bool get _busy => switch (state) {
    CodeChecking() || CodeResending() || CodeAccepted() => true,
    _ => false,
  };

  void _show(CodeState next) {
    if (!isClosed) emit(next); // the user may have gone back
  }
}
