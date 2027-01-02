import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/domain/repositories/app_version_repository.dart';
import 'package:sangh/domain/repositories/session_repository.dart';
import 'package:sangh/domain/utils/session_event.dart';

part 'session_state.dart';

/// Whether someone is signed in and may use the app. The only app-wide cubit; the
/// router's redirect follows it.
@lazySingleton
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._session, this._appVersion)
    : super(const SessionSignedOut()) {
    _events = _session.events.listen((event) {
      switch (event) {
        case SessionEvent.ended:
          _askedAgain = false;
          unawaited(_session.saveOnboarded(false)); // the next user may be new
          _change(const SessionSignedOut());
        case SessionEvent.onboardingRequired:
          _openOnboarding();
        case SessionEvent.updateRequired:
          _change(const SessionUpdateRequired());
      }
    });
  }

  final SessionRepository _session;
  final AppVersionRepository _appVersion;
  late final StreamSubscription<SessionEvent> _events;

  /// Whether the server has already sent this session back to onboarding.
  bool _askedAgain = false;

  /// Reads the saved session. It needs no network, so the first screen can wait
  /// for it.
  Future<void> restore() async {
    final hasSession = await _session.hasSession();
    if (!hasSession.fold((_) => false, (saved) => saved)) return;
    final onboarded = await _session.isOnboarded();
    _change(
      SessionSignedIn(
        onboarded: onboarded.fold((_) => false, (saved) => saved),
      ),
    );
  }

  /// Call after a sign-in, and when onboarding is done. If saving fails, the next
  /// start opens onboarding, which asks the server and comes back here.
  Future<void> signedIn({required bool onboarded}) async {
    await _session.saveOnboarded(onboarded);
    _change(SessionSignedIn(onboarded: onboarded));
  }

  /// The repository reports the end as an event, which signs out here too.
  Future<void> signOut() => _session.signOut();

  /// Without an answer the app carries on: a server that no longer supports this
  /// version refuses its requests, which leads to the same screen.
  Future<void> checkVersion() async {
    final required = await _appVersion.isUpdateRequired();
    if (required.fold((_) => false, (required) => required)) {
      _change(const SessionUpdateRequired());
    }
  }

  /// What the phone saved was wrong. Onboarding asks the server, which may say that
  /// it is done after all, so this happens once: a server that contradicts itself
  /// must not send the user back and forth.
  void _openOnboarding() {
    if (_askedAgain || state != const SessionSignedIn(onboarded: true)) return;
    _askedAgain = true;
    unawaited(_session.saveOnboarded(false));
    _change(const SessionSignedIn(onboarded: false));
  }

  void _change(SessionState next) {
    if (isClosed || state is SessionUpdateRequired) return;
    emit(next);
  }

  @override
  Future<void> close() async {
    await _events.cancel();
    return super.close();
  }
}
