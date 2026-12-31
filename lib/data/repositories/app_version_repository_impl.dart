import 'package:either_dart/either.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/call_with_error.dart';
import 'package:sangh/domain/repositories/app_version_repository.dart';
import 'package:sangh_api/sangh_api.dart';

@LazySingleton(as: AppVersionRepository)
class AppVersionRepositoryImpl implements AppVersionRepository {
  AppVersionRepositoryImpl(this._api, this._package);

  final SanghApi _api;
  final PackageInfo _package;

  @override
  Future<Either<AppError, bool>> isUpdateRequired() =>
      CallWithError.call(() async {
        final config = (await _api.getSystemApi().getAppConfig()).data!;
        final versions = defaultTargetPlatform == TargetPlatform.iOS
            ? config.ios
            : config.android;
        return isOlder(_package.version, versions.minVersion);
      });
}

/// Compares versions such as `1.10.0` number by number.
@visibleForTesting
bool isOlder(String version, String minimum) {
  final a = version.split('.').map(int.parse).toList();
  final b = minimum.split('.').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] < b[i];
  }
  return false;
}
