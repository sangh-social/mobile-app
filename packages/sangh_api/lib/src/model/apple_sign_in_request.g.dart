// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apple_sign_in_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AppleSignInRequest extends AppleSignInRequest {
  @override
  final String identityToken;
  @override
  final String authorizationCode;
  @override
  final String nonce;
  @override
  final String? fullName;

  factory _$AppleSignInRequest([
    void Function(AppleSignInRequestBuilder)? updates,
  ]) => (AppleSignInRequestBuilder()..update(updates))._build();

  _$AppleSignInRequest._({
    required this.identityToken,
    required this.authorizationCode,
    required this.nonce,
    this.fullName,
  }) : super._();
  @override
  AppleSignInRequest rebuild(
    void Function(AppleSignInRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AppleSignInRequestBuilder toBuilder() =>
      AppleSignInRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AppleSignInRequest &&
        identityToken == other.identityToken &&
        authorizationCode == other.authorizationCode &&
        nonce == other.nonce &&
        fullName == other.fullName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, identityToken.hashCode);
    _$hash = $jc(_$hash, authorizationCode.hashCode);
    _$hash = $jc(_$hash, nonce.hashCode);
    _$hash = $jc(_$hash, fullName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AppleSignInRequest')
          ..add('identityToken', identityToken)
          ..add('authorizationCode', authorizationCode)
          ..add('nonce', nonce)
          ..add('fullName', fullName))
        .toString();
  }
}

class AppleSignInRequestBuilder
    implements Builder<AppleSignInRequest, AppleSignInRequestBuilder> {
  _$AppleSignInRequest? _$v;

  String? _identityToken;
  String? get identityToken => _$this._identityToken;
  set identityToken(String? identityToken) =>
      _$this._identityToken = identityToken;

  String? _authorizationCode;
  String? get authorizationCode => _$this._authorizationCode;
  set authorizationCode(String? authorizationCode) =>
      _$this._authorizationCode = authorizationCode;

  String? _nonce;
  String? get nonce => _$this._nonce;
  set nonce(String? nonce) => _$this._nonce = nonce;

  String? _fullName;
  String? get fullName => _$this._fullName;
  set fullName(String? fullName) => _$this._fullName = fullName;

  AppleSignInRequestBuilder() {
    AppleSignInRequest._defaults(this);
  }

  AppleSignInRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _identityToken = $v.identityToken;
      _authorizationCode = $v.authorizationCode;
      _nonce = $v.nonce;
      _fullName = $v.fullName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AppleSignInRequest other) {
    _$v = other as _$AppleSignInRequest;
  }

  @override
  void update(void Function(AppleSignInRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AppleSignInRequest build() => _build();

  _$AppleSignInRequest _build() {
    final _$result =
        _$v ??
        _$AppleSignInRequest._(
          identityToken: BuiltValueNullFieldError.checkNotNull(
            identityToken,
            r'AppleSignInRequest',
            'identityToken',
          ),
          authorizationCode: BuiltValueNullFieldError.checkNotNull(
            authorizationCode,
            r'AppleSignInRequest',
            'authorizationCode',
          ),
          nonce: BuiltValueNullFieldError.checkNotNull(
            nonce,
            r'AppleSignInRequest',
            'nonce',
          ),
          fullName: fullName,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
