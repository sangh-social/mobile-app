// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AppConfig extends AppConfig {
  @override
  final AppVersions android;
  @override
  final AppVersions ios;

  factory _$AppConfig([void Function(AppConfigBuilder)? updates]) =>
      (AppConfigBuilder()..update(updates))._build();

  _$AppConfig._({required this.android, required this.ios}) : super._();
  @override
  AppConfig rebuild(void Function(AppConfigBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AppConfigBuilder toBuilder() => AppConfigBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AppConfig && android == other.android && ios == other.ios;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, android.hashCode);
    _$hash = $jc(_$hash, ios.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AppConfig')
          ..add('android', android)
          ..add('ios', ios))
        .toString();
  }
}

class AppConfigBuilder implements Builder<AppConfig, AppConfigBuilder> {
  _$AppConfig? _$v;

  AppVersionsBuilder? _android;
  AppVersionsBuilder get android => _$this._android ??= AppVersionsBuilder();
  set android(AppVersionsBuilder? android) => _$this._android = android;

  AppVersionsBuilder? _ios;
  AppVersionsBuilder get ios => _$this._ios ??= AppVersionsBuilder();
  set ios(AppVersionsBuilder? ios) => _$this._ios = ios;

  AppConfigBuilder() {
    AppConfig._defaults(this);
  }

  AppConfigBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _android = $v.android.toBuilder();
      _ios = $v.ios.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AppConfig other) {
    _$v = other as _$AppConfig;
  }

  @override
  void update(void Function(AppConfigBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AppConfig build() => _build();

  _$AppConfig _build() {
    _$AppConfig _$result;
    try {
      _$result =
          _$v ?? _$AppConfig._(android: android.build(), ios: ios.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'android';
        android.build();
        _$failedField = 'ios';
        ios.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'AppConfig',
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
