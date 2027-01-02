import 'package:either_dart/either.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh_api/sangh_api.dart';

abstract interface class AuthRepository {
  /// Emails a 6-digit code, whether or not the address has an account.
  Future<Either<AppError, void>> sendCode(String email);

  /// Signs in, creating the account on the first sign-in, and saves the session.
  Future<Either<AppError, SignInResponse>> verifyCode(
    String email,
    String code,
  );
}
