// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MeStatusEnum _$meStatusEnum_active = const MeStatusEnum._('active');
const MeStatusEnum _$meStatusEnum_suspended = const MeStatusEnum._('suspended');
const MeStatusEnum _$meStatusEnum_deleted = const MeStatusEnum._('deleted');
const MeStatusEnum _$meStatusEnum_unknownDefaultOpenApi = const MeStatusEnum._(
  'unknownDefaultOpenApi',
);

MeStatusEnum _$meStatusEnumValueOf(String name) {
  switch (name) {
    case 'active':
      return _$meStatusEnum_active;
    case 'suspended':
      return _$meStatusEnum_suspended;
    case 'deleted':
      return _$meStatusEnum_deleted;
    case 'unknownDefaultOpenApi':
      return _$meStatusEnum_unknownDefaultOpenApi;
    default:
      return _$meStatusEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<MeStatusEnum> _$meStatusEnumValues = BuiltSet<MeStatusEnum>(
  const <MeStatusEnum>[
    _$meStatusEnum_active,
    _$meStatusEnum_suspended,
    _$meStatusEnum_deleted,
    _$meStatusEnum_unknownDefaultOpenApi,
  ],
);

const MeSignInMethodsEnum _$meSignInMethodsEnum_google =
    const MeSignInMethodsEnum._('google');
const MeSignInMethodsEnum _$meSignInMethodsEnum_apple =
    const MeSignInMethodsEnum._('apple');
const MeSignInMethodsEnum _$meSignInMethodsEnum_email =
    const MeSignInMethodsEnum._('email');
const MeSignInMethodsEnum _$meSignInMethodsEnum_unknownDefaultOpenApi =
    const MeSignInMethodsEnum._('unknownDefaultOpenApi');

MeSignInMethodsEnum _$meSignInMethodsEnumValueOf(String name) {
  switch (name) {
    case 'google':
      return _$meSignInMethodsEnum_google;
    case 'apple':
      return _$meSignInMethodsEnum_apple;
    case 'email':
      return _$meSignInMethodsEnum_email;
    case 'unknownDefaultOpenApi':
      return _$meSignInMethodsEnum_unknownDefaultOpenApi;
    default:
      return _$meSignInMethodsEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<MeSignInMethodsEnum> _$meSignInMethodsEnumValues =
    BuiltSet<MeSignInMethodsEnum>(const <MeSignInMethodsEnum>[
      _$meSignInMethodsEnum_google,
      _$meSignInMethodsEnum_apple,
      _$meSignInMethodsEnum_email,
      _$meSignInMethodsEnum_unknownDefaultOpenApi,
    ]);

Serializer<MeStatusEnum> _$meStatusEnumSerializer = _$MeStatusEnumSerializer();
Serializer<MeSignInMethodsEnum> _$meSignInMethodsEnumSerializer =
    _$MeSignInMethodsEnumSerializer();

class _$MeStatusEnumSerializer implements PrimitiveSerializer<MeStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'active': 'active',
    'suspended': 'suspended',
    'deleted': 'deleted',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'active': 'active',
    'suspended': 'suspended',
    'deleted': 'deleted',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[MeStatusEnum];
  @override
  final String wireName = 'MeStatusEnum';

  @override
  Object serialize(
    Serializers serializers,
    MeStatusEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  MeStatusEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => MeStatusEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$MeSignInMethodsEnumSerializer
    implements PrimitiveSerializer<MeSignInMethodsEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'google': 'google',
    'apple': 'apple',
    'email': 'email',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'google': 'google',
    'apple': 'apple',
    'email': 'email',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[MeSignInMethodsEnum];
  @override
  final String wireName = 'MeSignInMethodsEnum';

  @override
  Object serialize(
    Serializers serializers,
    MeSignInMethodsEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  MeSignInMethodsEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => MeSignInMethodsEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$Me extends Me {
  @override
  final String id;
  @override
  final String? handle;
  @override
  final String? name;
  @override
  final String? bio;
  @override
  final String? photoUrl;
  @override
  final String? email;
  @override
  final MeStatusEnum status;
  @override
  final bool ageConfirmed;
  @override
  final bool onboarded;
  @override
  final DateTime? handleChangeableAt;
  @override
  final BuiltList<MeSignInMethodsEnum> signInMethods;
  @override
  final DateTime createdAt;

  factory _$Me([void Function(MeBuilder)? updates]) =>
      (MeBuilder()..update(updates))._build();

  _$Me._({
    required this.id,
    this.handle,
    this.name,
    this.bio,
    this.photoUrl,
    this.email,
    required this.status,
    required this.ageConfirmed,
    required this.onboarded,
    this.handleChangeableAt,
    required this.signInMethods,
    required this.createdAt,
  }) : super._();
  @override
  Me rebuild(void Function(MeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeBuilder toBuilder() => MeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Me &&
        id == other.id &&
        handle == other.handle &&
        name == other.name &&
        bio == other.bio &&
        photoUrl == other.photoUrl &&
        email == other.email &&
        status == other.status &&
        ageConfirmed == other.ageConfirmed &&
        onboarded == other.onboarded &&
        handleChangeableAt == other.handleChangeableAt &&
        signInMethods == other.signInMethods &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, handle.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, bio.hashCode);
    _$hash = $jc(_$hash, photoUrl.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, ageConfirmed.hashCode);
    _$hash = $jc(_$hash, onboarded.hashCode);
    _$hash = $jc(_$hash, handleChangeableAt.hashCode);
    _$hash = $jc(_$hash, signInMethods.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Me')
          ..add('id', id)
          ..add('handle', handle)
          ..add('name', name)
          ..add('bio', bio)
          ..add('photoUrl', photoUrl)
          ..add('email', email)
          ..add('status', status)
          ..add('ageConfirmed', ageConfirmed)
          ..add('onboarded', onboarded)
          ..add('handleChangeableAt', handleChangeableAt)
          ..add('signInMethods', signInMethods)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class MeBuilder implements Builder<Me, MeBuilder> {
  _$Me? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _handle;
  String? get handle => _$this._handle;
  set handle(String? handle) => _$this._handle = handle;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _bio;
  String? get bio => _$this._bio;
  set bio(String? bio) => _$this._bio = bio;

  String? _photoUrl;
  String? get photoUrl => _$this._photoUrl;
  set photoUrl(String? photoUrl) => _$this._photoUrl = photoUrl;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  MeStatusEnum? _status;
  MeStatusEnum? get status => _$this._status;
  set status(MeStatusEnum? status) => _$this._status = status;

  bool? _ageConfirmed;
  bool? get ageConfirmed => _$this._ageConfirmed;
  set ageConfirmed(bool? ageConfirmed) => _$this._ageConfirmed = ageConfirmed;

  bool? _onboarded;
  bool? get onboarded => _$this._onboarded;
  set onboarded(bool? onboarded) => _$this._onboarded = onboarded;

  DateTime? _handleChangeableAt;
  DateTime? get handleChangeableAt => _$this._handleChangeableAt;
  set handleChangeableAt(DateTime? handleChangeableAt) =>
      _$this._handleChangeableAt = handleChangeableAt;

  ListBuilder<MeSignInMethodsEnum>? _signInMethods;
  ListBuilder<MeSignInMethodsEnum> get signInMethods =>
      _$this._signInMethods ??= ListBuilder<MeSignInMethodsEnum>();
  set signInMethods(ListBuilder<MeSignInMethodsEnum>? signInMethods) =>
      _$this._signInMethods = signInMethods;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  MeBuilder() {
    Me._defaults(this);
  }

  MeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _handle = $v.handle;
      _name = $v.name;
      _bio = $v.bio;
      _photoUrl = $v.photoUrl;
      _email = $v.email;
      _status = $v.status;
      _ageConfirmed = $v.ageConfirmed;
      _onboarded = $v.onboarded;
      _handleChangeableAt = $v.handleChangeableAt;
      _signInMethods = $v.signInMethods.toBuilder();
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Me other) {
    _$v = other as _$Me;
  }

  @override
  void update(void Function(MeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Me build() => _build();

  _$Me _build() {
    _$Me _$result;
    try {
      _$result =
          _$v ??
          _$Me._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Me', 'id'),
            handle: handle,
            name: name,
            bio: bio,
            photoUrl: photoUrl,
            email: email,
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'Me',
              'status',
            ),
            ageConfirmed: BuiltValueNullFieldError.checkNotNull(
              ageConfirmed,
              r'Me',
              'ageConfirmed',
            ),
            onboarded: BuiltValueNullFieldError.checkNotNull(
              onboarded,
              r'Me',
              'onboarded',
            ),
            handleChangeableAt: handleChangeableAt,
            signInMethods: signInMethods.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'Me',
              'createdAt',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'signInMethods';
        signInMethods.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Me', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
