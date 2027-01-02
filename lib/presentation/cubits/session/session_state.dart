part of 'session_cubit.dart';

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

final class SessionSignedIn extends SessionState {
  const SessionSignedIn({required this.onboarded});

  /// False until the user's age, name and username are saved.
  final bool onboarded;

  @override
  List<Object?> get props => [onboarded];
}

/// This version is too old to use. Only installing a new one ends it.
final class SessionUpdateRequired extends SessionState {
  const SessionUpdateRequired();
}
