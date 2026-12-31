// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_sign_in_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoogleSignInRequest extends GoogleSignInRequest {
  @override
  final String idToken;
  @override
  final String nonce;

  factory _$GoogleSignInRequest([
    void Function(GoogleSignInRequestBuilder)? updates,
  ]) => (GoogleSignInRequestBuilder()..update(updates))._build();

  _$GoogleSignInRequest._({required this.idToken, required this.nonce})
    : super._();
  @override
  GoogleSignInRequest rebuild(
    void Function(GoogleSignInRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  GoogleSignInRequestBuilder toBuilder() =>
      GoogleSignInRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GoogleSignInRequest &&
        idToken == other.idToken &&
        nonce == other.nonce;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, idToken.hashCode);
    _$hash = $jc(_$hash, nonce.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoogleSignInRequest')
          ..add('idToken', idToken)
          ..add('nonce', nonce))
        .toString();
  }
}

class GoogleSignInRequestBuilder
    implements Builder<GoogleSignInRequest, GoogleSignInRequestBuilder> {
  _$GoogleSignInRequest? _$v;

  String? _idToken;
  String? get idToken => _$this._idToken;
  set idToken(String? idToken) => _$this._idToken = idToken;

  String? _nonce;
  String? get nonce => _$this._nonce;
  set nonce(String? nonce) => _$this._nonce = nonce;

  GoogleSignInRequestBuilder() {
    GoogleSignInRequest._defaults(this);
  }

  GoogleSignInRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _idToken = $v.idToken;
      _nonce = $v.nonce;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GoogleSignInRequest other) {
    _$v = other as _$GoogleSignInRequest;
  }

  @override
  void update(void Function(GoogleSignInRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GoogleSignInRequest build() => _build();

  _$GoogleSignInRequest _build() {
    final _$result =
        _$v ??
        _$GoogleSignInRequest._(
          idToken: BuiltValueNullFieldError.checkNotNull(
            idToken,
            r'GoogleSignInRequest',
            'idToken',
          ),
          nonce: BuiltValueNullFieldError.checkNotNull(
            nonce,
            r'GoogleSignInRequest',
            'nonce',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
