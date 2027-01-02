import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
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
import 'package:sangh/domain/utils/session_event.dart';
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
      api(),
      storage,
      SessionEvents(),
      SharedPreferencesAsync(),
    );
    expect((await session().isOnboarded()).right, isFalse);
    await session().saveOnboarded(true);
    expect((await session().isOnboarded()).right, isTrue);
  });

  group('signing out', () {
    late SessionEvents events;
    late List<SessionEvent> heard;

    setUp(() {
      setUpFakePhone(secure: savedTokens);
      storage = createStorage();
      events = SessionEvents();
      heard = [];
      events.stream.listen(heard.add);
    });

    Future<void> signOut() => SessionRepositoryImpl(
      createApiClient(
        flavor: Flavor.prod,
        appVersion: '0.1.0',
        storage: storage,
        events: events,
        adapter: server,
      ),
      storage,
      events,
      SharedPreferencesAsync(),
    ).signOut();

    Future<void> expectSignedOut() async {
      await pumpEventQueue();
      expect(heard, [SessionEvent.ended]);
      expect(await storage.read(), isNull);
      expect(await createStorage().read(), isNull); // also after a restart
    }

    test('ends the session on the server, then on the phone', () async {
      server.answer = (_) => ResponseBody.fromString('', 204);
      await signOut();
      expect(server.requests.single.path, '/auth/logout');
      expect(server.sentTokens, ['Bearer old']);
      await expectSignedOut();
    });

    test('refreshes an expired token first', () async {
      server.answer = (request) => switch (request) {
        _ when request.path == '/auth/refresh' => tokenPair('new', 'r2'),
        _ when request.headers['Authorization'] == 'Bearer new' =>
          ResponseBody.fromString('', 204),
        _ => apiError(401, 'token_expired'),
      };
      await signOut();
      expect(server.sentTokens.last, 'Bearer new');
      await expectSignedOut();
    });

    final failures = <String, ResponseBody Function(RequestOptions)>{
      'the server fails': (_) => apiError(500, 'internal'),
      'the session was over already': (_) => apiError(401, 'unauthenticated'),
      'there is no network': (request) => throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      ),
    };
    for (final MapEntry(key: name, value: answer) in failures.entries) {
      test('clears the phone when $name', () async {
        server.answer = answer;
        await signOut();
        await expectSignedOut();
      });
    }

    test('does not wait long, and a late answer changes nothing', () {
      fakeAsync((time) {
        final late = Completer<ResponseBody>();
        server.answer = (_) => late.future;
        var done = false;
        unawaited(signOut().then((_) => done = true));
        time.elapse(const Duration(seconds: 3));
        expect(done, isTrue);
        expect(heard, [SessionEvent.ended]);

        // Someone signs in before the old request is answered.
        const next = Tokens(access: 'a9', refresh: 'r9');
        unawaited(storage.save(next));
        late.complete(apiError(401, 'token_expired'));
        time.elapse(const Duration(minutes: 1));
        expect(server.requests, hasLength(1));
        expect(heard, hasLength(1));
        Tokens? saved;
        unawaited(storage.read().then((tokens) => saved = tokens));
        time.flushMicrotasks();
        expect(saved, next);
      });
    });
  });
}
