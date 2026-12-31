import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/utils/safe_log_interceptor.dart';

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
}
