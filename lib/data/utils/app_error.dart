import 'dart:io';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';

enum ErrorType { network, api, storage, unknown }

/// Why a repository call failed. Never show [cause] to the user or log it: it can
/// hold personal data.
class AppError extends Equatable {
  const AppError(
    this.type, {
    this.code,
    this.details,
    this.requestId,
    this.retryAfter,
    this.cause,
  });

  factory AppError.fromDio(DioException e) {
    final response = e.response;
    if (response == null) {
      return AppError(switch (e.error) {
        _ when isNetworkError(e) => ErrorType.network,
        PlatformException() =>
          ErrorType.storage, // the tokens could not be read
        _ => ErrorType.unknown,
      }, cause: e);
    }
    final body = errorBody(response);
    return AppError(
      // A good status with an exception means the body could not be read.
      e.type == DioExceptionType.badResponse
          ? ErrorType.api
          : ErrorType.unknown,
      code: body?['code'] as String?,
      details: body?['details'] as Map<String, dynamic>?,
      requestId:
          body?['request_id'] as String? ??
          response.headers.value('x-request-id'),
      retryAfter: retryAfterOf(response),
      cause: e,
    );
  }

  final ErrorType type;

  /// The API's stable code, such as `handle_taken`. Null when the answer did not
  /// come from our API, such as an error page from a proxy.
  final String? code;

  /// Extra facts that depend on [code].
  final Map<String, dynamic>? details;

  /// Finds the request in the server's logs.
  final String? requestId;

  /// How long the server asked us to wait.
  final Duration? retryAfter;

  /// The original exception, for debugging.
  final Object? cause;

  /// The fields that an `invalid_input` error names.
  Set<String> get badFields => switch (details?['fields']) {
    final List<dynamic> fields => {
      for (final field in fields)
        if (field case {'field': final String name}) name,
    },
    _ => const {},
  };

  @override
  List<Object?> get props => [type, code, details, requestId, retryAfter];
}

/// True when no answer arrived, so the request may or may not have run.
bool isNetworkError(DioException e) => switch (e.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.connectionError => true,
  // Such as a connection dropped halfway through the answer.
  DioExceptionType.unknown => e.response == null && e.error is IOException,
  _ => false,
};

/// The `error` object of our API's error shape, or null if this is not one. Read
/// by hand, so that one odd field cannot hide the code.
Map<String, dynamic>? errorBody(Response<dynamic>? response) =>
    switch (response?.data) {
      {'error': final Map<String, dynamic> body} when body['code'] is String =>
        {
          'code': body['code'],
          if (body['details'] case final Map<String, dynamic> details)
            'details': details,
          if (body['request_id'] case final String id) 'request_id': id,
        },
      _ => null,
    };

Duration? retryAfterOf(Response<dynamic>? response) {
  final seconds = int.tryParse(response?.headers.value('retry-after') ?? '');
  return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
}
