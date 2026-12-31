import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/utils/api_client.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/utils/flavor.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/router/app_router.dart';
import 'package:sangh_api/sangh_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Classes from packages, which cannot carry an injectable annotation.
@module
abstract class InjectableModule {
  @lazySingleton
  GoRouter router(SessionCubit session) => createRouter(session);

  @preResolve
  Future<PackageInfo> get packageInfo => PackageInfo.fromPlatform();

  // Tokens never move to another iPhone through a backup.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @lazySingleton
  SharedPreferencesAsync get preferences => SharedPreferencesAsync();

  @lazySingleton
  SanghApi api(
    Flavor flavor,
    PackageInfo package,
    TokenStorage storage,
    SessionEvents events,
  ) => createApiClient(
    flavor: flavor,
    appVersion: package.version,
    storage: storage,
    events: events,
  );
}
