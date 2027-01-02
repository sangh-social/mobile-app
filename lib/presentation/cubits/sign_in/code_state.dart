part of 'code_cubit.dart';

sealed class CodeState extends Equatable {
  const CodeState(this.resendAt);

  /// When the user may ask for a new code.
  final DateTime resendAt;

  @override
  List<Object?> get props => [resendAt];
}

/// Waiting for the six digits.
final class CodeEntry extends CodeState {
  const CodeEntry(super.resendAt);
}

final class CodeChecking extends CodeState {
  const CodeChecking(super.resendAt);
}

/// Wrong, used, expired, or cancelled after 5 wrong tries: the server never says
/// which.
final class CodeWrong extends CodeState {
  const CodeWrong(super.resendAt);
}

/// The code could not be checked, so it may still be right.
final class CodeFailed extends CodeState {
  const CodeFailed(super.resendAt, this.error);

  final AppError error;

  @override
  List<Object?> get props => [resendAt, error];
}

final class CodeResending extends CodeState {
  const CodeResending(super.resendAt);
}

final class CodeResendFailed extends CodeState {
  const CodeResendFailed(super.resendAt, this.error);

  final AppError error;

  @override
  List<Object?> get props => [resendAt, error];
}

/// Signed in. The router opens the next screen.
final class CodeAccepted extends CodeState {
  const CodeAccepted(super.resendAt, {required this.restored});

  /// The account was deleted, and this sign-in brought it back.
  final bool restored;

  @override
  List<Object?> get props => [resendAt, restored];
}
