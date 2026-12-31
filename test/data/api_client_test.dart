import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/utils/api_client.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/call_with_error.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/utils/flavor.dart';
import 'package:sangh/domain/utils/session_event.dart';
import 'package:sangh_api/sangh_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_phone.dart';
import '../helpers/fake_server.dart';

const _refresh = '/auth/refresh';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late TokenStorage storage;
  late List<SessionEvent> events;
  late FakeServer server;
  late SanghApi api;

  /// Accepts only [valid] as the access token, and refreshes to it.
  ResponseBody normalServer(RequestOptions request, {String valid = 'new'}) {
    if (request.path == _refresh) return tokenPair(valid, 'r2');
    return request.headers['Authorization'] == 'Bearer $valid'
        ? json(200, meJson())
        : apiError(401, 'token_expired');
  }

  setUp(() async {
    setUpFakePhone(secure: savedTokens);
    storage = createStorage();
    final sessionEvents = SessionEvents();
    events = [];
    sessionEvents.stream.listen(events.add);
    server = FakeServer(normalServer);
    api = createApiClient(
      flavor: Flavor.prod,
      appVersion: '1.2.3',
      storage: storage,
      events: sessionEvents,
      adapter: server,
      retryDelay: Duration.zero,
    );
  });

  Future<Response<MeResponse>> getMe() => api.getMeApi().getMe();
  Future<AppError> failure(Future<Object?> Function() call) async =>
      (await CallWithError.call(call)).left;
  Never offline(RequestOptions request) => throw DioException.connectionError(
    requestOptions: request,
    reason: 'offline',
  );

  group('headers', () {
    test('every request names the build, also the refresh', () async {
      await getMe();
      expect(server.count(_refresh), 1);
      for (final request in server.requests) {
        expect(request.headers['X-App-Version'], '1.2.3');
        expect(request.headers['X-Platform'], 'android');
      }
    });

    test('an iPhone says ios', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await getMe();
      expect(server.requests.first.headers['X-Platform'], 'ios');
    });

    test('a public endpoint gets no token', () async {
      server.answer = (_) => appConfig(min: '1.0.0');
      await api.getSystemApi().getAppConfig();
      expect(server.sentTokens, [null]);
    });
  });

  group('an expired access token', () {
    test('is replaced and the request repeated', () async {
      final response = await getMe();
      expect(response.data!.user.name, 'Priya');
      expect(server.sentTokens, ['Bearer old', null, 'Bearer new']);
      expect(
        await createStorage().read(),
        const Tokens(access: 'new', refresh: 'r2'),
      );
      expect(events, isEmpty);
    });

    test('a write is repeated with the same body', () async {
      await api.getMeApi().updateMe(
        updateMeRequest: UpdateMeRequest((b) => b.name = 'Asha'),
      );
      final writes = server.requests.where((r) => r.path == '/me');
      expect(writes, hasLength(2));
      expect(writes.map((r) => '${r.data}').toSet(), {'{name: Asha}'});
    });

    test('ten requests at once share one refresh', () async {
      server.answer = (request) async {
        // Answers come back at different times, some after the refresh.
        await Future<void>.delayed(
          Duration(milliseconds: request.path == _refresh ? 5 : 0),
        );
        if (request.path != _refresh) {
          await Future<void>.delayed(
            Duration(milliseconds: server.requests.length % 4 * 5),
          );
        }
        return normalServer(request);
      };
      final responses = await Future.wait([
        for (var i = 0; i < 10; i++) getMe(),
      ]);
      expect(responses.map((r) => r.statusCode), everyElement(200));
      expect(server.count(_refresh), 1);
    });

    test('expiring twice in a row does not loop', () async {
      server.answer = (request) => request.path == _refresh
          ? tokenPair('new', 'r2')
          : apiError(401, 'token_expired');
      final error = await failure(getMe);
      expect(error.code, 'token_expired');
      expect(server.count('/me'), 2);
      expect(server.count(_refresh), 1);
    });

    test('a later expiry refreshes again', () async {
      await getMe();
      server.answer = (request) => normalServer(request, valid: 'newer');
      await getMe();
      expect((await storage.read())!.access, 'newer');
      expect(server.count(_refresh), 2);
    });
  });

  group('a refresh that fails', () {
    test('because of the network keeps the user signed in', () async {
      server.answer = (request) =>
          request.path == _refresh ? offline(request) : normalServer(request);
      expect((await failure(getMe)).type, ErrorType.network);
      expect(events, isEmpty);
      expect((await storage.read())!.refresh, 'r1');
      expect(server.count(_refresh), 2, reason: 'repeated only once');

      server.answer = normalServer;
      expect((await getMe()).statusCode, 200, reason: 'works once back online');
    });

    test('because its answer got lost is repeated at once', () async {
      server.answer = (request) =>
          request.path == _refresh && server.count(_refresh) == 1
          ? offline(request)
          : normalServer(request);
      expect((await getMe()).statusCode, 200);
      final refreshes = server.requests.where((r) => r.path == _refresh);
      expect(refreshes.map((r) => '${r.data}'), [
        '{refresh_token: r1}',
        '{refresh_token: r1}',
      ]);
      expect((await storage.read())!.refresh, 'r2');
    });

    test('with a 503 or 429 keeps the user signed in', () async {
      for (final (status, code) in [
        (503, 'service_unavailable'),
        (429, 'rate_limited'),
      ]) {
        server.answer = (request) => request.path == _refresh
            ? apiError(status, code)
            : normalServer(request);
        server.requests.clear();
        expect((await failure(getMe)).code, code);
        expect(server.count(_refresh), 1);
      }
      expect(events, isEmpty);
      expect(await storage.read(), isNotNull);
    });

    test('with a 401 ends the session, once', () async {
      server.answer = (request) => request.path == _refresh
          ? apiError(401, 'unauthenticated')
          : apiError(401, 'token_expired');
      await Future.wait([for (var i = 0; i < 5; i++) failure(getMe)]);
      expect(events, [SessionEvent.ended]);
      expect(await createStorage().read(), isNull);
      expect(server.count(_refresh), 1);
    });

    test('is not undone by a sign-in that happened meanwhile', () async {
      const other = Tokens(access: 'other', refresh: 'x1');
      for (final answer in [
        () => tokenPair('new', 'r2'),
        () => apiError(401, 'unauthenticated'),
      ]) {
        await storage.save(const Tokens(access: 'old', refresh: 'r1'));
        server.answer = (request) async {
          if (request.path != _refresh) return normalServer(request);
          await storage.save(other);
          return answer();
        };
        await failure(getMe);
        expect(await storage.read(), other);
      }
      expect(events, isEmpty);
    });
  });

  group('a request from before another user signed in', () {
    // Accepts any token of the other user, so a repeat would succeed.
    ResponseBody acceptOther(RequestOptions request) =>
        request.headers['Authorization'] == 'Bearer other'
        ? json(200, meJson())
        : apiError(401, 'token_expired');

    Future<void> switchUser() async {
      await storage.clear();
      await storage.save(const Tokens(access: 'other', refresh: 'x1'));
    }

    test('is not repeated as that user after an expired token', () async {
      server.answer = (request) async {
        final answer = acceptOther(request);
        await switchUser();
        return answer;
      };
      await failure(
        () => api.getMeApi().updateMe(
          updateMeRequest: UpdateMeRequest((b) => b.name = 'Asha'),
        ),
      );
      expect(server.sentTokens, ['Bearer old']);
      expect((await storage.read())!.access, 'other');
      expect(events, isEmpty);
    });

    test('is not retried as that user after a network error', () async {
      server.answer = (request) async {
        if (server.requests.length > 1) return acceptOther(request);
        await switchUser();
        return offline(request);
      };
      await failure(getMe);
      expect(server.sentTokens, ['Bearer old']);
    });
  });

  group('401 unauthenticated', () {
    test('ends the session', () async {
      server.answer = (_) => apiError(401, 'unauthenticated');
      expect((await failure(getMe)).code, 'unauthenticated');
      await pumpEventQueue();
      expect(events, [SessionEvent.ended]);
      expect(await storage.read(), isNull);
      expect(server.count(_refresh), 0);
    });

    test('about an older token leaves the session alone', () async {
      server.answer = (_) async {
        await storage.save(const Tokens(access: 'other', refresh: 'x1'));
        return apiError(401, 'unauthenticated');
      };
      await failure(getMe);
      await pumpEventQueue();
      expect(events, isEmpty);
      expect((await storage.read())!.access, 'other');
    });
  });

  test('a 426 reports that an update is required', () async {
    server.answer = (_) => apiError(426, 'app_update_required');
    expect((await failure(getMe)).code, 'app_update_required');
    await pumpEventQueue();
    expect(events, [SessionEvent.updateRequired]);
    expect(await storage.read(), isNotNull);
  });

  group('retries', () {
    test('a GET is tried three times on network errors and 503', () async {
      for (final answer in <ResponseBody Function(RequestOptions)>[
        offline,
        (_) => apiError(503, 'service_unavailable'),
      ]) {
        server
          ..requests.clear()
          ..answer = answer;
        await failure(getMe);
        expect(server.requests, hasLength(3));
      }
    });

    test('a GET that then succeeds is a success', () async {
      server.answer = (request) => server.requests.length == 1
          ? offline(request)
          : normalServer(request, valid: 'old');
      expect((await getMe()).statusCode, 200);
    });

    test('a connection cut halfway counts as a network error', () async {
      server.answer = (_) => throw const HttpException('closed');
      expect((await failure(getMe)).type, ErrorType.network);
      expect(server.requests, hasLength(3));
    });

    test('nothing else is repeated', () async {
      Future<Object?> write() => api.getAuthApi().logout();
      for (final (call, answer)
          in <
            (Future<Object?> Function(), ResponseBody Function(RequestOptions))
          >[
            (write, offline),
            (write, (_) => apiError(503, 'service_unavailable')),
            (getMe, (_) => apiError(429, 'rate_limited')),
            (getMe, (_) => apiError(500, 'internal')),
            (
              getMe,
              (_) => apiError(
                503,
                'service_unavailable',
                headers: {'retry-after': '60'},
              ),
            ),
          ]) {
        server
          ..requests.clear()
          ..answer = answer;
        await failure(call);
        expect(server.requests, hasLength(1));
      }
    });
  });

  group('errors', () {
    test('carry the code, details, request id and waiting time', () async {
      server.answer = (_) => apiError(
        429,
        'rate_limited',
        details: {'limit': 5, 'window': '1h'},
        headers: {'retry-after': '90'},
      );
      expect(
        await failure(getMe),
        const AppError(
          ErrorType.api,
          code: 'rate_limited',
          details: {'limit': 5, 'window': '1h'},
          requestId: requestId,
          retryAfter: Duration(seconds: 90),
        ),
      );
    });

    test(
      'from a proxy, without our error shape, are still api errors',
      () async {
        server.answer = (_) => ResponseBody.fromString(
          '<html>Bad gateway</html>',
          502,
          headers: {
            'content-type': ['text/html'],
            'x-request-id': ['from-header'],
          },
        );
        expect(
          await failure(getMe),
          const AppError(ErrorType.api, requestId: 'from-header'),
        );
      },
    );

    test('from the phone storage are storage errors', () async {
      final secure = _MockSecureStorage();
      when(() => secure.read(key: any(named: 'key')))
          .thenThrow(PlatformException(code: 'locked'));
      final broken = createApiClient(
        flavor: Flavor.prod,
        appVersion: '1.2.3',
        storage: TokenStorage(secure, SharedPreferencesAsync()),
        events: SessionEvents(),
        adapter: server,
      );
      final error = await failure(() => broken.getMeApi().getMe());
      expect(error.type, ErrorType.storage);
      expect(server.requests, isEmpty);
    });

    test('an answer that cannot be read is unexpected', () async {
      server.answer = (_) => json(200, {'user': 1});
      expect((await failure(getMe)).type, ErrorType.unknown);
    });
  });

  test('values and fields added by a newer server are accepted', () async {
    final body = meJson(status: 'on_holiday', methods: ['email', 'passkey']);
    (body['user']! as Map<String, Object?>)['new_field'] = {'a': 1};
    server.answer = (_) => json(200, body);
    final user = (await getMe()).data!.user;
    expect(user.status, MeStatusEnum.unknownDefaultOpenApi);
    expect(user.signInMethods, [
      MeSignInMethodsEnum.email,
      MeSignInMethodsEnum.unknownDefaultOpenApi,
    ]);
  });
}
