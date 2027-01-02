import 'package:either_dart/either.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/domain/utils/session_event.dart';

abstract interface class SessionRepository {
  Stream<SessionEvent> get events;

  /// Whether a session is saved on this phone.
  Future<Either<AppError, bool>> hasSession();

  /// What [saveOnboarded] saved last, so that the app can start without a network.
  Future<Either<AppError, bool>> isOnboarded();

  Future<Either<AppError, void>> saveOnboarded(bool onboarded);

  /// Ends the session on the server if it answers soon, and always on this phone.
  /// [SessionEvent.ended] tells the rest of the app.
  Future<void> signOut();
}
