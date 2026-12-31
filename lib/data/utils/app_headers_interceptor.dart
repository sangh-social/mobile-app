import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Tells the server which build is calling. It refuses versions it no longer
/// supports.
class AppHeadersInterceptor extends Interceptor {
  AppHeadersInterceptor(this._appVersion);

  final String _appVersion;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-App-Version'] = _appVersion;
    options.headers['X-Platform'] = defaultTargetPlatform == TargetPlatform.iOS
        ? 'ios'
        : 'android';
    handler.next(options);
  }
}
