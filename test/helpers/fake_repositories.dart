import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/domain/repositories/app_version_repository.dart';
import 'package:sangh/domain/repositories/auth_repository.dart';
import 'package:sangh/domain/repositories/profile_repository.dart';
import 'package:sangh/domain/repositories/session_repository.dart';
import 'package:sangh/domain/utils/session_event.dart';
import 'package:sangh_api/sangh_api.dart';

import 'fake_server.dart';

class FakeSessionRepository implements SessionRepository {
  final controller = StreamController<SessionEvent>.broadcast();
  Either<AppError, bool> saved = const Right(false);

  @override
  Stream<SessionEvent> get events => controller.stream;

  @override
  Future<Either<AppError, bool>> hasSession() async => saved;

  Either<AppError, bool> onboarded = const Right(false);

  @override
  Future<Either<AppError, bool>> isOnboarded() async => onboarded;

  @override
  Future<Either<AppError, void>> saveOnboarded(bool value) async {
    onboarded = Right(value);
    return const Right(null);
  }

  int signOuts = 0;
  FutureOr<void> Function() onSignOut = () {};

  @override
  Future<void> signOut() async {
    signOuts++;
    await onSignOut();
    saved = const Right(false);
    controller.add(SessionEvent.ended);
  }
}

class FakeAppVersionRepository implements AppVersionRepository {
  Either<AppError, bool> updateRequired = const Right(false);

  @override
  Future<Either<AppError, bool>> isUpdateRequired() async => updateRequired;
}

/// A test sets what each call answers, and reads what was asked.
class FakeAuthRepository implements AuthRepository {
  final sentTo = <String>[];
  final codes = <String>[];

  FutureOr<Either<AppError, void>> Function() onSend = () => const Right(null);
  FutureOr<Either<AppError, SignInResponse>> Function() onVerify = () =>
      Right(signedIn());

  @override
  Future<Either<AppError, void>> sendCode(String email) async {
    sentTo.add(email);
    return onSend();
  }

  @override
  Future<Either<AppError, SignInResponse>> verifyCode(
    String email,
    String code,
  ) async {
    codes.add(code);
    return onVerify();
  }
}

class FakeProfileRepository implements ProfileRepository {
  /// Every call in order, such as `check priya.k`.
  final calls = <String>[];

  FutureOr<Either<AppError, Me>> Function() onGet = () => Right(newUser());
  FutureOr<Either<AppError, HandleAvailability>> Function(String) onCheck = (
    _,
  ) => Right(handle(available: true));
  FutureOr<Either<AppError, Me>> Function() onConfirmAge = () =>
      Right(newUser(ageConfirmed: true));
  FutureOr<Either<AppError, Me>> Function() onUpdate = () => Right(user());

  @override
  Future<Either<AppError, Me>> getMe() async {
    calls.add('get');
    return onGet();
  }

  @override
  Future<Either<AppError, HandleAvailability>> checkHandle(
    String handle,
  ) async {
    calls.add('check $handle');
    return onCheck(handle);
  }

  @override
  Future<Either<AppError, Me>> confirmAge() async {
    calls.add('age');
    return onConfirmAge();
  }

  @override
  Future<Either<AppError, Me>> updateProfile({
    required String name,
    required String handle,
  }) async {
    calls.add('update $name $handle');
    return onUpdate();
  }
}

/// Someone who finished onboarding.
Me user() => _me(meJson());

Me newUser({String? name, String? handle, bool ageConfirmed = false}) => _me(
  meJson(
    name: name,
    handle: handle,
    ageConfirmed: ageConfirmed,
    onboarded: false,
  ),
);

Me _me(Map<String, Object?> json) =>
    standardSerializers.deserializeWith(MeResponse.serializer, json)!.user;

HandleAvailability handle({required bool available, bool valid = true}) =>
    standardSerializers.deserializeWith(HandleAvailability.serializer, {
      'available': available,
      'valid': valid,
    })!;

SignInResponse signedIn({bool onboarded = true, bool restored = false}) =>
    standardSerializers.deserializeWith(
      SignInResponse.serializer,
      signInJson(
        user: meJson(onboarded: onboarded),
        restored: restored,
      ),
    )!;

AppError apiFailure(
  String code, {
  Duration? retryAfter,
  List<String> fields = const [],
}) => AppError(
  ErrorType.api,
  code: code,
  retryAfter: retryAfter,
  details: {
    'fields': [
      for (final field in fields) {'field': field, 'reason': 'for developers'},
    ],
  },
);

/// Answers after a moment, as a real server does, so that the screen shows that it
/// is working first.
Future<Either<AppError, T>> slowly<T>(Either<AppError, T> answer) =>
    Future.delayed(const Duration(milliseconds: 100), () => answer);
