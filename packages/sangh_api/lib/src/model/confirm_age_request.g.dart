// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_age_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConfirmAgeRequest extends ConfirmAgeRequest {
  @override
  final bool ageConfirmed;

  factory _$ConfirmAgeRequest([
    void Function(ConfirmAgeRequestBuilder)? updates,
  ]) => (ConfirmAgeRequestBuilder()..update(updates))._build();

  _$ConfirmAgeRequest._({required this.ageConfirmed}) : super._();
  @override
  ConfirmAgeRequest rebuild(void Function(ConfirmAgeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConfirmAgeRequestBuilder toBuilder() =>
      ConfirmAgeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConfirmAgeRequest && ageConfirmed == other.ageConfirmed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, ageConfirmed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'ConfirmAgeRequest',
    )..add('ageConfirmed', ageConfirmed)).toString();
  }
}

class ConfirmAgeRequestBuilder
    implements Builder<ConfirmAgeRequest, ConfirmAgeRequestBuilder> {
  _$ConfirmAgeRequest? _$v;

  bool? _ageConfirmed;
  bool? get ageConfirmed => _$this._ageConfirmed;
  set ageConfirmed(bool? ageConfirmed) => _$this._ageConfirmed = ageConfirmed;

  ConfirmAgeRequestBuilder() {
    ConfirmAgeRequest._defaults(this);
  }

  ConfirmAgeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _ageConfirmed = $v.ageConfirmed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConfirmAgeRequest other) {
    _$v = other as _$ConfirmAgeRequest;
  }

  @override
  void update(void Function(ConfirmAgeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConfirmAgeRequest build() => _build();

  _$ConfirmAgeRequest _build() {
    final _$result =
        _$v ??
        _$ConfirmAgeRequest._(
          ageConfirmed: BuiltValueNullFieldError.checkNotNull(
            ageConfirmed,
            r'ConfirmAgeRequest',
            'ageConfirmed',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
