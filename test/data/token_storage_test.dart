import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_phone.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  const tokens = Tokens(access: 'a', refresh: 'r');

  test(
    'saved tokens are there after a restart, and gone after clear',
    () async {
      setUpFakePhone();
      await createStorage().save(tokens);
      expect(await createStorage().read(), tokens);
      await createStorage().clear();
      expect(await createStorage().read(), isNull);
    },
  );

  test('the first launch clears what an uninstalled app left behind', () async {
    setUpFakePhone(secure: savedTokens, launchedBefore: false);
    expect(await createStorage().read(), isNull);
    await createStorage().save(tokens);
    expect(await createStorage().read(), tokens, reason: 'second launch');
  });

  test('new tokens are used even when saving them fails', () async {
    setUpFakePhone();
    final secure = _MockSecureStorage();
    when(
      () => secure.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(PlatformException(code: 'full'));
    final storage = TokenStorage(secure, SharedPreferencesAsync());
    await expectLater(
      () => storage.save(tokens),
      throwsA(isA<PlatformException>()),
    );
    expect(await storage.read(), tokens);
  });

  test('a failed read is tried again', () async {
    setUpFakePhone();
    final secure = _MockSecureStorage();
    final storage = TokenStorage(secure, SharedPreferencesAsync());
    when(() => secure.read(key: any(named: 'key')))
        .thenThrow(PlatformException(code: 'locked'));
    await expectLater(storage.read(), throwsA(isA<PlatformException>()));
    when(() => secure.read(key: any(named: 'key')))
        .thenAnswer((_) async => savedTokens['tokens']);
    expect((await storage.read())?.access, 'old');
  });

  test('tokens are never printed', () {
    const secret = Tokens(access: 'secret-a', refresh: 'secret-r');
    expect('$secret', isNot(contains('secret')));
  });
}
