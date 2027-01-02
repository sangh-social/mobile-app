import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:sangh/data/utils/app_error.dart';

/// Prints one line per request in the dev app. It leaves out headers, bodies and
/// query text, which hold tokens, login codes, emails and what people write, and
/// hides the username in a path.
class SafeLogInterceptor extends Interceptor {
  SafeLogInterceptor({this.write = _toConsole});

  final void Function(String line) write;

  static void _toConsole(String line) => log(line, name: 'api');

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    write('${_request(response.requestOptions)} ${response.statusCode}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final error = AppError.fromDio(err);
    write(
      [
        _request(err.requestOptions),
        err.response?.statusCode ?? err.type.name,
        ?error.code,
        ?error.requestId,
      ].join(' '),
    );
    handler.next(err);
  }

  String _request(RequestOptions options) =>
      '${options.method} '
      '${options.path.replaceFirst(RegExp('^/handles/[^/]+'), '/handles/***')}';
}
