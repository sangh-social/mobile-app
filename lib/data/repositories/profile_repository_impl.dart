import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/call_with_error.dart';
import 'package:sangh/domain/repositories/profile_repository.dart';
import 'package:sangh_api/sangh_api.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._api);

  final SanghApi _api;

  @override
  Future<Either<AppError, Me>> getMe() => CallWithError.call(
    () async => (await _api.getMeApi().getMe()).data!.user,
  );

  @override
  Future<Either<AppError, HandleAvailability>> checkHandle(String handle) =>
      CallWithError.call(
        () async =>
            (await _api.getAuthApi().checkHandleAvailable(handle: handle))
                .data!,
      );

  @override
  Future<Either<AppError, Me>> confirmAge() => CallWithError.call(() async {
    final response = await _api.getAuthApi().confirmAge(
      confirmAgeRequest: ConfirmAgeRequest((b) => b.ageConfirmed = true),
    );
    return response.data!.user;
  });

  @override
  Future<Either<AppError, Me>> updateProfile({
    required String name,
    required String handle,
  }) => CallWithError.call(() async {
    final response = await _api.getMeApi().updateMe(
      updateMeRequest: UpdateMeRequest(
        (b) => b
          ..name = name
          ..handle = handle,
      ),
    );
    return response.data!.user;
  });
}
