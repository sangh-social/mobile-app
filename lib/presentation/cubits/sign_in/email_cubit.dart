import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/domain/repositories/auth_repository.dart';

part 'email_state.dart';

/// First step of signing in: asks for a code by email.
@injectable
class EmailCubit extends Cubit<EmailState> {
  EmailCubit(this._auth) : super(const EmailEditing());

  // Only catches typing mistakes. The server has the last word.
  static final _format = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final AuthRepository _auth;

  Future<void> send(String typed) async {
    if (state is EmailSending) return;
    final email = typed.trim();
    if (!_format.hasMatch(email)) return emit(const EmailInvalid());

    emit(const EmailSending());
    final result = await _auth.sendCode(email);
    if (isClosed) return;
    emit(
      result.fold(
        (error) => error.badFields.contains('email')
            ? const EmailInvalid()
            : EmailFailed(error),
        (_) => EmailSent(email),
      ),
    );
  }

  /// Takes the message away once the user starts to correct the address.
  void edited() {
    if (state is EmailInvalid || state is EmailFailed) {
      emit(const EmailEditing());
    }
  }
}
