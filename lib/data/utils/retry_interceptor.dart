import 'package:dio/dio.dart';
import 'package:sangh/data/utils/app_error.dart';

/// Repeats a GET that got no answer or a 503. Never a write: it may already have
/// run, and would then happen twice.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {this.delay = const Duration(seconds: 1)});

  static const _maxRetries = 2;
  static const _maxWait = Duration(seconds: 5);
  static const _countKey = 'retries';

  final Dio _dio;

  /// The wait before the first retry. It doubles for the next.
  final Duration delay;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final count = options.extra[_countKey] as int? ?? 0;
    final wait = retryAfterOf(err.response) ?? delay * (1 << count);
    final canRetry =
        options.method == 'GET' &&
        (isNetworkError(err) || err.response?.statusCode == 503) &&
        count < _maxRetries &&
        wait <= _maxWait;
    if (!canRetry) return handler.next(err);

    await Future<void>.delayed(wait);
    options.extra[_countKey] = count + 1;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
