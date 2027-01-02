part of 'email_cubit.dart';

sealed class EmailState extends Equatable {
  const EmailState();

  @override
  List<Object?> get props => [];
}

final class EmailEditing extends EmailState {
  const EmailEditing();
}

/// This is not an email address.
final class EmailInvalid extends EmailState {
  const EmailInvalid();
}

final class EmailSending extends EmailState {
  const EmailSending();
}

final class EmailFailed extends EmailState {
  const EmailFailed(this.error);

  final AppError error;

  @override
  List<Object?> get props => [error];
}

final class EmailSent extends EmailState {
  const EmailSent(this.email);

  final String email;

  @override
  List<Object?> get props => [email];

  /// Emails must never be printed.
  @override
  bool get stringify => false;
}
