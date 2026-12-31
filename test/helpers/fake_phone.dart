import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Replaces the plugins that need a real phone with ones in memory.
void setUpFakePhone({
  Map<String, String> secure = const {},
  bool launchedBefore = true,
}) {
  FlutterSecureStorage.setMockInitialValues({...secure});
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData({
        if (launchedBefore) 'launched_before': true,
      });
  PackageInfo.setMockInitialValues(
    appName: 'Sangh',
    packageName: 'com.sanghsocial.app',
    version: '0.1.0',
    buildNumber: '1',
    buildSignature: '',
  );
}

const savedTokens = {'tokens': '{"access":"old","refresh":"r1"}'};

TokenStorage createStorage() =>
    TokenStorage(const FlutterSecureStorage(), SharedPreferencesAsync());
