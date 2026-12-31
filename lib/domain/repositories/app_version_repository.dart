import 'package:either_dart/either.dart';
import 'package:sangh/data/utils/app_error.dart';

abstract interface class AppVersionRepository {
  /// Whether this version is below the minimum the server supports.
  Future<Either<AppError, bool>> isUpdateRequired();
}
