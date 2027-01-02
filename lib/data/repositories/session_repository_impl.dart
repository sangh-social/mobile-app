import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/data/data_source/token_storage.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/data/utils/call_with_error.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/domain/repositories/session_repository.dart';
import 'package:sangh/domain/utils/session_event.dart';
import 'package:sangh_api/sangh_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: SessionRepository)
class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(
    this._api,
    this._storage,
    this._events,
    this._preferences,
  );

  static const _onboardedKey = 'onboarded';

  /// Nobody waits longer than this to sign out.
  static const _logoutWait = Duration(seconds: 3);

  final SanghApi _api;
  final TokenStorage _storage;
  final SessionEvents _events;
  final SharedPreferencesAsync _preferences;

  @override
  Stream<SessionEvent> get events => _events.stream;

  @override
  Future<Either<AppError, bool>> hasSession() =>
      CallWithError.call(() async => await _storage.read() != null);

  @override
  Future<Either<AppError, bool>> isOnboarded() => CallWithError.call(
    () async => await _preferences.getBool(_onboardedKey) ?? false,
  );

  @override
  Future<Either<AppError, void>> saveOnboarded(bool onboarded) =>
      CallWithError.call(() => _preferences.setBool(_onboardedKey, onboarded));

  @override
  Future<void> signOut() async {
    final session = _storage.session;
    // Before the tokens go, because the call needs them. If it fails, the server's
    // session ends by itself after 30 days without use.
    await CallWithError.call(
      () => _api.getAuthApi().logout().timeout(_logoutWait),
    );
    // The server may have said that the session was over already.
    if (_storage.session != session) return;
    await CallWithError.call(_storage.clear);
    _events.add(SessionEvent.ended);
  }
}
