import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/call_with_error.dart';
import 'package:sangh/domain/repositories/auth_repository.dart';
import 'package:sangh_api/sangh_api.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._storage);

  final SanghApi _api;
  final TokenStorage _storage;

  @override
  Future<Either<AppError, void>> sendCode(String email) => CallWithError.call(
    () => _api.getAuthApi().startEmailSignIn(
      emailStartRequest: EmailStartRequest((b) => b.email = email),
    ),
  );

  @override
  Future<Either<AppError, SignInResponse>> verifyCode(
    String email,
    String code,
  ) => CallWithError.call(() async {
    final response = await _api.getAuthApi().verifyEmailSignIn(
      emailVerifyRequest: EmailVerifyRequest(
        (b) => b
          ..email = email
          ..code = code,
      ),
    );
    final signIn = response.data!;
    try {
      await _storage.save(
        Tokens(access: signIn.accessToken, refresh: signIn.refreshToken),
      );
    } on PlatformException {
      // They still work from memory until the app closes. Failing here would
      // be worse, because the code cannot be used again.
    }
    return signIn;
  });
}
