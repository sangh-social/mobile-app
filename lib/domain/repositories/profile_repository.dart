import 'package:either_dart/either.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh_api/sangh_api.dart';

abstract interface class ProfileRepository {
  Future<Either<AppError, Me>> getMe();

  /// Only a hint: someone else may take the handle a moment later.
  Future<Either<AppError, HandleAvailability>> checkHandle(String handle);

  /// Records that the user is 18 or older. Doing it twice changes nothing.
  Future<Either<AppError, Me>> confirmAge();

  Future<Either<AppError, Me>> updateProfile({
    required String name,
    required String handle,
  });
}
