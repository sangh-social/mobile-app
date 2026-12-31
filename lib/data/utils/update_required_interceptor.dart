import 'package:dio/dio.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/utils/session_event.dart';

/// Any request can be the one that learns this version is too old.
class UpdateRequiredInterceptor extends Interceptor {
  UpdateRequiredInterceptor(this._events);

  final SessionEvents _events;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 426) {
      _events.add(SessionEvent.updateRequired);
    }
    handler.next(err);
  }
}
