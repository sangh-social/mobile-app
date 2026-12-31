// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handle_availability.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HandleAvailability extends HandleAvailability {
  @override
  final bool available;
  @override
  final bool valid;

  factory _$HandleAvailability([
    void Function(HandleAvailabilityBuilder)? updates,
  ]) => (HandleAvailabilityBuilder()..update(updates))._build();

  _$HandleAvailability._({required this.available, required this.valid})
    : super._();
  @override
  HandleAvailability rebuild(
    void Function(HandleAvailabilityBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  HandleAvailabilityBuilder toBuilder() =>
      HandleAvailabilityBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HandleAvailability &&
        available == other.available &&
        valid == other.valid;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, available.hashCode);
    _$hash = $jc(_$hash, valid.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HandleAvailability')
          ..add('available', available)
          ..add('valid', valid))
        .toString();
  }
}

class HandleAvailabilityBuilder
    implements Builder<HandleAvailability, HandleAvailabilityBuilder> {
  _$HandleAvailability? _$v;

  bool? _available;
  bool? get available => _$this._available;
  set available(bool? available) => _$this._available = available;

  bool? _valid;
  bool? get valid => _$this._valid;
  set valid(bool? valid) => _$this._valid = valid;

  HandleAvailabilityBuilder() {
    HandleAvailability._defaults(this);
  }

  HandleAvailabilityBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _available = $v.available;
      _valid = $v.valid;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HandleAvailability other) {
    _$v = other as _$HandleAvailability;
  }

  @override
  void update(void Function(HandleAvailabilityBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HandleAvailability build() => _build();

  _$HandleAvailability _build() {
    final _$result =
        _$v ??
        _$HandleAvailability._(
          available: BuiltValueNullFieldError.checkNotNull(
            available,
            r'HandleAvailability',
            'available',
          ),
          valid: BuiltValueNullFieldError.checkNotNull(
            valid,
            r'HandleAvailability',
            'valid',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
