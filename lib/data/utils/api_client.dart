import 'package:dio/dio.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/utils/app_headers_interceptor.dart';
import 'package:sangh/data/utils/auth_interceptor.dart';
import 'package:sangh/data/utils/retry_interceptor.dart';
import 'package:sangh/data/utils/safe_log_interceptor.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/data/utils/update_required_interceptor.dart';
import 'package:sangh/domain/utils/flavor.dart';
import 'package:sangh_api/sangh_api.dart';

/// The generated client with the app's HTTP behaviour. [adapter] and [retryDelay]
/// are for tests.
SanghApi createApiClient({
  required Flavor flavor,
  required String appVersion,
  required TokenStorage storage,
  required SessionEvents events,
  HttpClientAdapter? adapter,
  Duration retryDelay = const Duration(seconds: 1),
}) {
  Dio createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: flavor.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;
    dio.interceptors.addAll([
      if (flavor == Flavor.dev) SafeLogInterceptor(),
      AppHeadersInterceptor(appVersion),
      UpdateRequiredInterceptor(events),
    ]);
    return dio;
  }

  // An empty list keeps out the generated client's own token handling.
  final refreshApi = SanghApi(dio: createDio(), interceptors: []).getAuthApi();
  final dio = createDio();
  dio.interceptors.addAll([
    AuthInterceptor(dio, refreshApi, storage, events),
    RetryInterceptor(dio, delay: retryDelay),
  ]);
  return SanghApi(dio: dio, interceptors: []);
}
