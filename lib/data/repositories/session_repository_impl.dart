import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/call_with_error.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/repositories/session_repository.dart';
import 'package:sangh/domain/utils/session_event.dart';

@LazySingleton(as: SessionRepository)
class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(this._storage, this._events);

  final TokenStorage _storage;
  final SessionEvents _events;

  @override
  Stream<SessionEvent> get events => _events.stream;

  @override
  Future<Either<AppError, bool>> hasSession() =>
      CallWithError.call(() async => await _storage.read() != null);
}
