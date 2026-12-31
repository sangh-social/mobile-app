// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_in_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SignInResponse extends SignInResponse {
  @override
  final String accessToken;
  @override
  final String refreshToken;
  @override
  final DateTime accessTokenExpiresAt;
  @override
  final Me user;
  @override
  final bool onboardingRequired;
  @override
  final bool restored;

  factory _$SignInResponse([void Function(SignInResponseBuilder)? updates]) =>
      (SignInResponseBuilder()..update(updates))._build();

  _$SignInResponse._({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAt,
    required this.user,
    required this.onboardingRequired,
    required this.restored,
  }) : super._();
  @override
  SignInResponse rebuild(void Function(SignInResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SignInResponseBuilder toBuilder() => SignInResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SignInResponse &&
        accessToken == other.accessToken &&
        refreshToken == other.refreshToken &&
        accessTokenExpiresAt == other.accessTokenExpiresAt &&
        user == other.user &&
        onboardingRequired == other.onboardingRequired &&
        restored == other.restored;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jc(_$hash, accessTokenExpiresAt.hashCode);
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jc(_$hash, onboardingRequired.hashCode);
    _$hash = $jc(_$hash, restored.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SignInResponse')
          ..add('accessToken', accessToken)
          ..add('refreshToken', refreshToken)
          ..add('accessTokenExpiresAt', accessTokenExpiresAt)
          ..add('user', user)
          ..add('onboardingRequired', onboardingRequired)
          ..add('restored', restored))
        .toString();
  }
}

class SignInResponseBuilder
    implements Builder<SignInResponse, SignInResponseBuilder> {
  _$SignInResponse? _$v;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  DateTime? _accessTokenExpiresAt;
  DateTime? get accessTokenExpiresAt => _$this._accessTokenExpiresAt;
  set accessTokenExpiresAt(DateTime? accessTokenExpiresAt) =>
      _$this._accessTokenExpiresAt = accessTokenExpiresAt;

  MeBuilder? _user;
  MeBuilder get user => _$this._user ??= MeBuilder();
  set user(MeBuilder? user) => _$this._user = user;

  bool? _onboardingRequired;
  bool? get onboardingRequired => _$this._onboardingRequired;
  set onboardingRequired(bool? onboardingRequired) =>
      _$this._onboardingRequired = onboardingRequired;

  bool? _restored;
  bool? get restored => _$this._restored;
  set restored(bool? restored) => _$this._restored = restored;

  SignInResponseBuilder() {
    SignInResponse._defaults(this);
  }

  SignInResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accessToken = $v.accessToken;
      _refreshToken = $v.refreshToken;
      _accessTokenExpiresAt = $v.accessTokenExpiresAt;
      _user = $v.user.toBuilder();
      _onboardingRequired = $v.onboardingRequired;
      _restored = $v.restored;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SignInResponse other) {
    _$v = other as _$SignInResponse;
  }

  @override
  void update(void Function(SignInResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SignInResponse build() => _build();

  _$SignInResponse _build() {
    _$SignInResponse _$result;
    try {
      _$result =
          _$v ??
          _$SignInResponse._(
            accessToken: BuiltValueNullFieldError.checkNotNull(
              accessToken,
              r'SignInResponse',
              'accessToken',
            ),
            refreshToken: BuiltValueNullFieldError.checkNotNull(
              refreshToken,
              r'SignInResponse',
              'refreshToken',
            ),
            accessTokenExpiresAt: BuiltValueNullFieldError.checkNotNull(
              accessTokenExpiresAt,
              r'SignInResponse',
              'accessTokenExpiresAt',
            ),
            user: user.build(),
            onboardingRequired: BuiltValueNullFieldError.checkNotNull(
              onboardingRequired,
              r'SignInResponse',
              'onboardingRequired',
            ),
            restored: BuiltValueNullFieldError.checkNotNull(
              restored,
              r'SignInResponse',
              'restored',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SignInResponse',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
