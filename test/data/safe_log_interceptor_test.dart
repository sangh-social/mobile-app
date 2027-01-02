import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/utils/safe_log_interceptor.dart';
import 'package:sangh_api/sangh_api.dart';

import '../helpers/fake_server.dart';

void main() {
  test('logs what is needed to find a problem, and nothing private', () async {
    final lines = <String>[];
    final server = FakeServer((_) => tokenPair('secret-a', 'secret-r'));
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = server
      ..interceptors.add(SafeLogInterceptor(write: lines.add));
    Future<void> send() => dio.post<Object>(
      '/auth/email/verify',
      data: {'email': 'priya@example.com', 'code': '123456'},
      queryParameters: {'q': 'secret-search'},
      options: Options(headers: {'Authorization': 'Bearer secret'}),
    );

    await send();
    server.answer = (_) => apiError(400, 'invalid_code');
    await expectLater(send(), throwsA(isA<DioException>()));

    expect(lines, [
      'POST /auth/email/verify 200',
      'POST /auth/email/verify 400 invalid_code $requestId',
    ]);
  });

  test('hides the username in a path', () async {
    final lines = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = FakeServer((_) => json(200, {}))
      ..interceptors.add(SafeLogInterceptor(write: lines.add));
    await SanghApi(dio: dio, interceptors: [])
        .getAuthApi()
        .checkHandleAvailable(handle: 'priya.k')
        .then<void>((_) {}, onError: (_) {}); // only the log matters here
    expect(lines.single, startsWith('GET /handles/***/available '));
  });
}
