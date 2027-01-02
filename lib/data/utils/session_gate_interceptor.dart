import 'package:dio/dio.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/utils/session_event.dart';

/// Any request can be the one that learns this version is too old, or that the
/// account still needs onboarding.
class SessionGateInterceptor extends Interceptor {
  SessionGateInterceptor(this._events);

  final SessionEvents _events;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 426) {
      _events.add(SessionEvent.updateRequired);
    } else if (errorBody(err.response)?['code'] == 'onboarding_required') {
      _events.add(SessionEvent.onboardingRequired);
    }
    handler.next(err);
  }
}
