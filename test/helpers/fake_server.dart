import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers requests in place of the network, so tests run the real interceptors.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.answer);

  FutureOr<ResponseBody> Function(RequestOptions request) answer;
  final requests = <RequestOptions>[];

  /// The `Authorization` header each request had when it was sent.
  final sentTokens = <String?>[];

  int count(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    sentTokens.add(options.headers['Authorization'] as String?);
    return answer(options);
  }

  @override
  void close({bool force = false}) {}
}

const requestId = '0192f3a2-05d8-7c66-8a1f-6e0b3d9c2f14';

ResponseBody json(
  int status,
  Object? body, {
  Map<String, String> headers = const {},
}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    'content-type': ['application/json'],
    for (final MapEntry(:key, :value) in headers.entries) key: [value],
  },
);

ResponseBody apiError(
  int status,
  String code, {
  Object? details,
  Map<String, String> headers = const {},
}) => json(status, {
  'error': {
    'code': code,
    'message': 'For developers only.',
    'details': details,
    'request_id': requestId,
  },
}, headers: headers);

ResponseBody tokenPair(String access, String refresh) => json(200, {
  'access_token': access,
  'refresh_token': refresh,
  'access_token_expires_at': '2026-12-03T10:15:00.123Z',
});

ResponseBody appConfig({required String min}) {
  final versions = {'min_version': min, 'latest_version': '99.0.0'};
  return json(200, {'android': versions, 'ios': versions});
}

Map<String, Object?> meJson({
  String status = 'active',
  List<String> methods = const ['email'],
  String? name = 'Priya',
  String? handle = 'priya.k',
  bool ageConfirmed = true,
  bool onboarded = true,
}) => {
  'user': {
    'id': '0192f3a1-7c4e-7b21-9d53-2f6a8c1e4b70',
    'handle': handle,
    'name': name,
    'bio': null,
    'photo_url': null,
    'email': 'priya@example.com',
    'status': status,
    'age_confirmed': ageConfirmed,
    'onboarded': onboarded,
    'handle_changeable_at': null,
    'sign_in_methods': methods,
    'created_at': '2026-12-03T10:00:00.123Z',
  },
};

Map<String, Object?> signInJson({
  Map<String, Object?>? user,
  bool restored = false,
}) {
  final me = user ?? meJson();
  return {
    'access_token': 'a1',
    'refresh_token': 'r1',
    'access_token_expires_at': '2026-12-03T10:15:00.123Z',
    ...me,
    'onboarding_required': !((me['user']! as Map)['onboarded'] as bool),
    'restored': restored,
  };
}
