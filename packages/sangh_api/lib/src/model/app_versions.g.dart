// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_versions.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AppVersions extends AppVersions {
  @override
  final String minVersion;
  @override
  final String latestVersion;

  factory _$AppVersions([void Function(AppVersionsBuilder)? updates]) =>
      (AppVersionsBuilder()..update(updates))._build();

  _$AppVersions._({required this.minVersion, required this.latestVersion})
    : super._();
  @override
  AppVersions rebuild(void Function(AppVersionsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AppVersionsBuilder toBuilder() => AppVersionsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AppVersions &&
        minVersion == other.minVersion &&
        latestVersion == other.latestVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, minVersion.hashCode);
    _$hash = $jc(_$hash, latestVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AppVersions')
          ..add('minVersion', minVersion)
          ..add('latestVersion', latestVersion))
        .toString();
  }
}

class AppVersionsBuilder implements Builder<AppVersions, AppVersionsBuilder> {
  _$AppVersions? _$v;

  String? _minVersion;
  String? get minVersion => _$this._minVersion;
  set minVersion(String? minVersion) => _$this._minVersion = minVersion;

  String? _latestVersion;
  String? get latestVersion => _$this._latestVersion;
  set latestVersion(String? latestVersion) =>
      _$this._latestVersion = latestVersion;

  AppVersionsBuilder() {
    AppVersions._defaults(this);
  }

  AppVersionsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _minVersion = $v.minVersion;
      _latestVersion = $v.latestVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AppVersions other) {
    _$v = other as _$AppVersions;
  }

  @override
  void update(void Function(AppVersionsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AppVersions build() => _build();

  _$AppVersions _build() {
    final _$result =
        _$v ??
        _$AppVersions._(
          minVersion: BuiltValueNullFieldError.checkNotNull(
            minVersion,
            r'AppVersions',
            'minVersion',
          ),
          latestVersion: BuiltValueNullFieldError.checkNotNull(
            latestVersion,
            r'AppVersions',
            'latestVersion',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
