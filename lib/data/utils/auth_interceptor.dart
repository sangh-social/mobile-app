import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/utils/session_event.dart';
import 'package:sangh_api/sangh_api.dart';

/// Adds the access token, and replaces it when it has expired.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio, this._refreshApi, this._storage, this._events);

  static const _tokenKey = 'access_token';
  static const _sessionKey = 'session';
  static const _repeatedKey = 'repeated_after_refresh';

  final Dio _dio;

  /// Must use a dio without this interceptor.
  final AuthApi _refreshApi;
  final TokenStorage _storage;
  final SessionEvents _events;

  /// The refresh under way, shared by every request that needs it. The server ends
  /// the session when an old refresh token is used late, so there is only ever one.
  Future<Tokens?>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_needsToken(options)) return handler.next(options);
    try {
      final token = (await _storage.read())?.access;
      // A repeated request must never run as whoever signed in since.
      final session = options.extra[_sessionKey] ??= _storage.session;
      if (session != _storage.session) {
        return handler.reject(
          DioException.requestCancelled(
            requestOptions: options,
            reason: 'the session it belongs to is over',
          ),
        );
      }
      options.extra[_tokenKey] = token;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (!_needsToken(options) || err.response?.statusCode != 401) {
      return handler.next(err);
    }
    try {
      final sent = options.extra[_tokenKey] as String?;
      switch (errorBody(err.response)?['code']) {
        case 'token_expired' when options.extra[_repeatedKey] != true:
          if (await _freshTokens(sent) == null) return handler.next(err);
          options.extra[_repeatedKey] = true;
          return handler.resolve(await _dio.fetch<dynamic>(options));
        case 'unauthenticated':
          // A late answer about an older token says nothing about this session.
          final current = await _storage.read();
          if (current != null && current.access == sent) await _endSession();
      }
      handler.next(err);
    } on DioException catch (e) {
      // The refresh or the repeat failed. On a network error the user stays
      // signed in.
      handler.next(e);
    } catch (e) {
      handler.next(DioException(requestOptions: options, error: e));
    }
  }

  /// The generated client marks each request with the security the spec gives it.
  bool _needsToken(RequestOptions options) =>
      options.extra['secure'] is List<Map<String, String>> &&
      (options.extra['secure'] as List<Map<String, String>>).isNotEmpty;

  /// Tokens newer than [expired], or null when the session is over.
  Future<Tokens?> _freshTokens(String? expired) async {
    if (_refreshing case final refreshing?) return refreshing;
    final current = await _storage.read();
    // Another request may have started or finished a refresh meanwhile.
    if (_refreshing case final refreshing?) return refreshing;
    if (current == null || current.access != expired) return current;
    return _refreshing = _refresh(current)
        .whenComplete(() => _refreshing = null);
  }

  Future<Tokens?> _refresh(Tokens old) async {
    final TokenPair pair;
    try {
      pair = await _requestTokens(old.refresh);
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
      if (await _storage.read() == old) await _endSession();
      return null;
    }
    // The user may have signed out, or in as someone else, during the refresh.
    if (await _storage.read() != old) return null;
    final tokens = Tokens(access: pair.accessToken, refresh: pair.refreshToken);
    try {
      await _storage.replace(tokens);
    } on PlatformException {
      // They still work from memory until the app closes.
    }
    return tokens;
  }

  /// Repeats once when no answer came. The server may have replaced the token
  /// already, and takes the old one for only 60 more seconds.
  Future<TokenPair> _requestTokens(String refreshToken) async {
    Future<TokenPair> send() async {
      final response = await _refreshApi.refreshSession(
        refreshRequest: RefreshRequest((b) => b.refreshToken = refreshToken),
      );
      return response.data!;
    }

    try {
      return await send();
    } on DioException catch (e) {
      if (!isNetworkError(e)) rethrow;
      return send();
    }
  }

  Future<void> _endSession() async {
    try {
      await _storage.clear();
    } finally {
      _events.add(SessionEvent.ended);
    }
  }
}
