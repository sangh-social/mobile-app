// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:go_router/go_router.dart' as _i583;
import 'package:injectable/injectable.dart' as _i526;
import 'package:package_info_plus/package_info_plus.dart' as _i655;
import 'package:sangh/data/data_source/token_storage.dart' as _i252;
import 'package:sangh/data/repositories/app_version_repository_impl.dart'
    as _i737;
import 'package:sangh/data/repositories/auth_repository_impl.dart' as _i457;
import 'package:sangh/data/repositories/profile_repository_impl.dart' as _i1019;
import 'package:sangh/data/repositories/session_repository_impl.dart' as _i335;
import 'package:sangh/data/utils/session_events.dart' as _i190;
import 'package:sangh/di/di_module.dart' as _i704;
import 'package:sangh/domain/repositories/app_version_repository.dart' as _i396;
import 'package:sangh/domain/repositories/auth_repository.dart' as _i751;
import 'package:sangh/domain/repositories/profile_repository.dart' as _i501;
import 'package:sangh/domain/repositories/session_repository.dart' as _i729;
import 'package:sangh/domain/utils/flavor.dart' as _i80;
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart'
    as _i158;
import 'package:sangh/presentation/cubits/session/session_cubit.dart' as _i615;
import 'package:sangh/presentation/cubits/sign_in/code_cubit.dart' as _i510;
import 'package:sangh/presentation/cubits/sign_in/email_cubit.dart' as _i154;
import 'package:sangh_api/sangh_api.dart' as _i445;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final injectableModule = _$InjectableModule();
    await gh.factoryAsync<_i655.PackageInfo>(
      () => injectableModule.packageInfo,
      preResolve: true,
    );
    gh.lazySingleton<_i190.SessionEvents>(() => _i190.SessionEvents());
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => injectableModule.secureStorage,
    );
    gh.lazySingleton<_i460.SharedPreferencesAsync>(
      () => injectableModule.preferences,
    );
    gh.lazySingleton<_i252.TokenStorage>(
      () => _i252.TokenStorage(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i460.SharedPreferencesAsync>(),
      ),
    );
    gh.lazySingleton<_i445.SanghApi>(
      () => injectableModule.api(
        gh<_i80.Flavor>(),
        gh<_i655.PackageInfo>(),
        gh<_i252.TokenStorage>(),
        gh<_i190.SessionEvents>(),
      ),
    );
    gh.lazySingleton<_i501.ProfileRepository>(
      () => _i1019.ProfileRepositoryImpl(gh<_i445.SanghApi>()),
    );
    gh.lazySingleton<_i396.AppVersionRepository>(
      () => _i737.AppVersionRepositoryImpl(
        gh<_i445.SanghApi>(),
        gh<_i655.PackageInfo>(),
      ),
    );
    gh.lazySingleton<_i751.AuthRepository>(
      () => _i457.AuthRepositoryImpl(
        gh<_i445.SanghApi>(),
        gh<_i252.TokenStorage>(),
      ),
    );
    gh.lazySingleton<_i729.SessionRepository>(
      () => _i335.SessionRepositoryImpl(
        gh<_i445.SanghApi>(),
        gh<_i252.TokenStorage>(),
        gh<_i190.SessionEvents>(),
        gh<_i460.SharedPreferencesAsync>(),
      ),
    );
    gh.lazySingleton<_i615.SessionCubit>(
      () => _i615.SessionCubit(
        gh<_i729.SessionRepository>(),
        gh<_i396.AppVersionRepository>(),
      ),
    );
    gh.factoryParam<_i510.CodeCubit, String, dynamic>(
      (email, _) => _i510.CodeCubit(
        gh<_i751.AuthRepository>(),
        gh<_i615.SessionCubit>(),
        email,
      ),
    );
    gh.factory<_i158.OnboardingCubit>(
      () => _i158.OnboardingCubit(
        gh<_i501.ProfileRepository>(),
        gh<_i615.SessionCubit>(),
      ),
    );
    gh.factory<_i154.EmailCubit>(
      () => _i154.EmailCubit(gh<_i751.AuthRepository>()),
    );
    gh.lazySingleton<_i583.GoRouter>(
      () => injectableModule.router(gh<_i615.SessionCubit>()),
    );
    return this;
  }
}

class _$InjectableModule extends _i704.InjectableModule {}
