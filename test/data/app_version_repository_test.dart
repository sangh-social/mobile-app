import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sangh/data/repositories/app_version_repository_impl.dart';
import 'package:sangh/data/utils/api_client.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/utils/flavor.dart';

import '../helpers/fake_phone.dart';
import '../helpers/fake_server.dart';

void main() {
  test('versions are compared number by number', () {
    for (final (version, minimum, older) in [
      ('1.2.0', '1.2.0', false),
      ('1.9.0', '1.10.0', true),
      ('1.10.0', '1.9.0', false),
      ('0.9.9', '1.0.0', true),
      ('2.0.0', '1.9.9', false),
      ('1.2.3', '1.2.4', true),
    ]) {
      expect(isOlder(version, minimum), older, reason: '$version < $minimum');
    }
  });

  test('an update is required only below the minimum', () async {
    setUpFakePhone(); // version 0.1.0
    final server = FakeServer((_) => appConfig(min: '0.1.0'));
    final repository = AppVersionRepositoryImpl(
      createApiClient(
        flavor: Flavor.prod,
        appVersion: '0.1.0',
        storage: createStorage(),
        events: SessionEvents(),
        adapter: server,
      ),
      await PackageInfo.fromPlatform(),
    );
    expect((await repository.isUpdateRequired()).right, isFalse);
    server.answer = (_) => appConfig(min: '0.2.0');
    expect((await repository.isUpdateRequired()).right, isTrue);
  });
}
