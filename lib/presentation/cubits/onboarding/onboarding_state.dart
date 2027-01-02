part of 'onboarding_cubit.dart';

sealed class OnboardingState extends Equatable {
  const OnboardingState();

  @override
  List<Object?> get props => [];

  /// Names must never be printed.
  @override
  bool get stringify => false;
}

/// Reading what the account has already.
final class OnboardingLoading extends OnboardingState {
  const OnboardingLoading();
}

final class OnboardingLoadFailed extends OnboardingState {
  const OnboardingLoadFailed(this.error);

  final AppError error;

  @override
  List<Object?> get props => [error];
}

final class OnboardingForm extends OnboardingState {
  const OnboardingForm({
    required this.name,
    required this.handle,
    required this.adult,
    this.nameRefused = false,
    this.handleStatus = HandleStatus.empty,
    this.handleError,
    this.saving = false,
    this.leaving = false,
    this.error,
  });

  /// The API's limit. It counts code points, as [String.runes] does.
  static const maxName = 60;

  final String name;
  final String handle;

  /// The box "I'm 18 or older" is ticked.
  final bool adult;

  /// The server did not accept the name, such as one that shows nothing.
  final bool nameRefused;

  final HandleStatus handleStatus;

  /// Why the check failed, for [HandleStatus.checkFailed].
  final AppError? handleError;

  final bool saving;

  /// Signing out, to use another email.
  final bool leaving;

  /// Why the last save failed, unless a field shows it.
  final AppError? error;

  bool get nameTooLong => name.trim().runes.length > maxName;

  bool get canContinue =>
      name.trim().isNotEmpty &&
      !nameTooLong &&
      !nameRefused &&
      handleStatus == HandleStatus.available &&
      adult &&
      !busy;

  bool get busy => saving || leaving;

  /// [handleError] and [error] are about the last call only, so they are not kept.
  OnboardingForm copyWith({
    String? name,
    String? handle,
    bool? adult,
    bool? nameRefused,
    HandleStatus? handleStatus,
    AppError? handleError,
    bool? saving,
    bool? leaving,
    AppError? error,
  }) => OnboardingForm(
    name: name ?? this.name,
    handle: handle ?? this.handle,
    adult: adult ?? this.adult,
    nameRefused: nameRefused ?? this.nameRefused,
    handleStatus: handleStatus ?? this.handleStatus,
    handleError: handleStatus == null ? this.handleError : handleError,
    saving: saving ?? this.saving,
    leaving: leaving ?? this.leaving,
    error: error,
  );

  @override
  List<Object?> get props => [
    name,
    handle,
    adult,
    nameRefused,
    handleStatus,
    handleError,
    saving,
    leaving,
    error,
  ];
}

enum HandleStatus {
  empty,
  tooShort,

  /// A character other than a-z, 0-9, dot and underscore.
  wrongCharacter,

  /// A dot at the start or end, or two in a row.
  wrongDots,

  /// The server knows a format rule that this version does not.
  invalid,

  checking,
  available,

  /// Someone has it, or it is reserved: the server does not say which.
  taken,
  checkFailed,
}
