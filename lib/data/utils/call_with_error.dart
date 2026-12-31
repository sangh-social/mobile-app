import 'package:dio/dio.dart';
import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:sangh/data/utils/app_error.dart';

/// Wraps every repository call that can fail, so no exception reaches a cubit.
class CallWithError {
  const CallWithError._();

  static Future<Either<AppError, T>> call<T>(Future<T> Function() f) async {
    try {
      return Right(await f());
    } on DioException catch (e) {
      return Left(AppError.fromDio(e));
    } on PlatformException catch (e) {
      return Left(AppError(ErrorType.storage, cause: e));
    } catch (e) {
      return Left(AppError(ErrorType.unknown, cause: e));
    }
  }
}
