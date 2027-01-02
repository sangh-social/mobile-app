import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/repositories/auth_repository_impl.dart';
import 'package:sangh/data/repositories/profile_repository_impl.dart';
import 'package:sangh/data/repositories/session_repository_impl.dart';
import 'package:sangh/data/utils/api_client.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/utils/flavor.dart';
import 'package:sangh_api/sangh_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_phone.dart';
import '../helpers/fake_server.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late FakeServer server;
  late TokenStorage storage;

  SanghApi api() => createApiClient(
    flavor: Flavor.prod,
    appVersion: '0.1.0',
    storage: storage,
    events: SessionEvents(),
    adapter: server,
    retryDelay: Duration.zero,
  );

  setUp(() {
    setUpFakePhone();
    storage = createStorage();
    server = FakeServer((_) => json(200, signInJson()));
  });

  Object? body(RequestOptions request) => request.data is String
      ? jsonDecode(request.data as String)
      : request.data;

  group('auth', () {
    test('sends a code', () async {
      server.answer = (_) => ResponseBody.fromString('', 204);
      final result = await AuthRepositoryImpl(
        api(),
        storage,
      ).sendCode('asha@example.com');
      expect(result.isRight, isTrue);
      expect(server.requests.single.path, '/auth/email/start');
      expect(body(server.requests.single), {'email': 'asha@example.com'});
    });

    test('the right code saves the session', () async {
      final result = await AuthRepositoryImpl(
        api(),
        storage,
      ).verifyCode('asha@example.com', '012345');
      expect(result.right.user.onboarded, isTrue);
      expect(body(server.requests.single), {
        'email': 'asha@example.com',
        'code': '012345',
      });
      // Read by a new storage, as the next start of the app does.
      expect(
        await createStorage().read(),
        const Tokens(access: 'a1', refresh: 'r1'),
      );
    });

    test('a wrong code saves nothing', () async {
      server.answer = (_) => apiError(400, 'invalid_code');
      final result = await AuthRepositoryImpl(
        api(),
        storage,
      ).verifyCode('asha@example.com', '012345');
      expect(result.left.code, 'invalid_code');
      expect(await storage.read(), isNull);
    });

    test('a phone that cannot save still signs in', () async {
      final secure = _MockSecureStorage();
      when(
        () => secure.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenThrow(PlatformException(code: 'broken'));
      storage = TokenStorage(secure, SharedPreferencesAsync());
      final result = await AuthRepositoryImpl(
        api(),
        storage,
      ).verifyCode('asha@example.com', '012345');
      expect(result.isRight, isTrue);
      expect((await storage.read())?.access, 'a1');
    });
  });

  group('profile', () {
    test('reads, checks and saves', () async {
      final profile = ProfileRepositoryImpl(api());
      server.answer = (_) => json(200, meJson());
      expect((await profile.getMe()).right.name, 'Priya');
      expect((await profile.confirmAge()).right.ageConfirmed, isTrue);
      expect(body(server.requests.last), {'age_confirmed': true});
      await profile.updateProfile(name: 'Asha', handle: 'asha.r');
      // Nothing else is sent, not even as null.
      expect(body(server.requests.last), {'name': 'Asha', 'handle': 'asha.r'});
      expect(server.requests.last.method, 'PATCH');

      server.answer = (_) => json(200, {'available': false, 'valid': true});
      expect((await profile.checkHandle('asha.r')).right.available, isFalse);
      expect(server.requests.last.path, '/handles/asha.r/available');
    });

    test('names the fields the server refused', () async {
      server.answer = (_) => apiError(
        400,
        'invalid_input',
        details: {
          'fields': [
            {'field': 'name', 'reason': 'must not be empty'},
          ],
        },
      );
      final result = await ProfileRepositoryImpl(api())
          .updateProfile(name: ' ', handle: 'asha.r');
      expect(result.left.badFields, {'name'});
    });
  });

  test('finished onboarding is remembered', () async {
    SessionRepositoryImpl session() => SessionRepositoryImpl(
      storage,
      SessionEvents(),
      SharedPreferencesAsync(),
    );
    expect((await session().isOnboarded()).right, isFalse);
    await session().saveOnboarded(true);
    expect((await session().isOnboarded()).right, isTrue);
  });
}
