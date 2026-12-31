import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Tokens extends Equatable {
  const Tokens({required this.access, required this.refresh});

  final String access;
  final String refresh;

  @override
  List<Object?> get props => [access, refresh];

  /// Tokens must never be printed.
  @override
  bool get stringify => false;
}

/// The session's tokens, encrypted by the phone and kept in memory after the
/// first read.
@lazySingleton
class TokenStorage {
  TokenStorage(this._secure, this._preferences);

  // Both tokens are one value, so a crash can never leave half a pair.
  static const _key = 'tokens';
  static const _launchedKey = 'launched_before';

  final FlutterSecureStorage _secure;
  final SharedPreferencesAsync _preferences;

  Tokens? _tokens;
  Future<void>? _loading;
  int _session = 0;

  /// Changes whenever someone signs in or out, so a late request can tell that it
  /// belongs to an earlier session.
  int get session => _session;

  Future<Tokens?> read() async {
    try {
      await (_loading ??= _load());
    } catch (_) {
      _loading = null; // the next read tries again
      rethrow;
    }
    return _tokens;
  }

  /// Starts a session, after a sign-in.
  Future<void> save(Tokens tokens) {
    _session++;
    return replace(tokens);
  }

  /// Puts new tokens in the same session. They count from this moment, even if
  /// saving them fails: the server has already replaced the old ones.
  Future<void> replace(Tokens tokens) {
    _set(tokens);
    return _secure.write(
      key: _key,
      value: jsonEncode({'access': tokens.access, 'refresh': tokens.refresh}),
    );
  }

  Future<void> clear() {
    _session++;
    _set(null);
    return _secure.delete(key: _key);
  }

  void _set(Tokens? tokens) {
    _tokens = tokens;
    _loading = Future.value();
  }

  Future<void> _load() async {
    // The iOS keychain can survive an uninstall; the preferences do not.
    if (await _preferences.getBool(_launchedKey) != true) {
      await _secure.deleteAll();
      await _preferences.setBool(_launchedKey, true);
    }
    final saved = await _secure.read(key: _key);
    if (saved == null) return;
    final json = jsonDecode(saved) as Map<String, dynamic>;
    _tokens = Tokens(
      access: json['access'] as String,
      refresh: json['refresh'] as String,
    );
  }
}
