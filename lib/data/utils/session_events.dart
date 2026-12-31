import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:sangh/domain/utils/session_event.dart';

/// Carries events from the interceptors to the session cubit.
@lazySingleton
class SessionEvents {
  final _controller = StreamController<SessionEvent>.broadcast();

  Stream<SessionEvent> get stream => _controller.stream;

  void add(SessionEvent event) => _controller.add(event);
}
