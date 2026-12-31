//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'me.g.dart';

/// The signed-in user's own profile, including private settings
///
/// Properties:
/// * [id] 
/// * [handle] - Null until chosen during onboarding
/// * [name] 
/// * [bio] 
/// * [photoUrl] 
/// * [email] - A verified email from one of the sign-in methods
/// * [status] 
/// * [ageConfirmed] 
/// * [onboarded] 
/// * [handleChangeableAt] - When the handle may next change; null if it may change now
/// * [signInMethods] 
/// * [createdAt] 
@BuiltValue()
abstract class Me implements Built<Me, MeBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// Null until chosen during onboarding
  @BuiltValueField(wireName: r'handle')
  String? get handle;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'bio')
  String? get bio;

  @BuiltValueField(wireName: r'photo_url')
  String? get photoUrl;

  /// A verified email from one of the sign-in methods
  @BuiltValueField(wireName: r'email')
  String? get email;

  @BuiltValueField(wireName: r'status')
  MeStatusEnum get status;
  // enum statusEnum {  active,  suspended,  deleted,  };

  @BuiltValueField(wireName: r'age_confirmed')
  bool get ageConfirmed;

  @BuiltValueField(wireName: r'onboarded')
  bool get onboarded;

  /// When the handle may next change; null if it may change now
  @BuiltValueField(wireName: r'handle_changeable_at')
  DateTime? get handleChangeableAt;

  @BuiltValueField(wireName: r'sign_in_methods')
  BuiltList<MeSignInMethodsEnum> get signInMethods;
  // enum signInMethodsEnum {  google,  apple,  email,  };

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  Me._();

  factory Me([void updates(MeBuilder b)]) = _$Me;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Me> get serializer => _$MeSerializer();
}

class _$MeSerializer implements PrimitiveSerializer<Me> {
  @override
  final Iterable<Type> types = const [Me, _$Me];

  @override
  final String wireName = r'Me';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Me object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'handle';
    yield object.handle == null ? null : serializers.serialize(
      object.handle,
      specifiedType: const FullType.nullable(String),
    );
    yield r'name';
    yield object.name == null ? null : serializers.serialize(
      object.name,
      specifiedType: const FullType.nullable(String),
    );
    yield r'bio';
    yield object.bio == null ? null : serializers.serialize(
      object.bio,
      specifiedType: const FullType.nullable(String),
    );
    yield r'photo_url';
    yield object.photoUrl == null ? null : serializers.serialize(
      object.photoUrl,
      specifiedType: const FullType.nullable(String),
    );
    yield r'email';
    yield object.email == null ? null : serializers.serialize(
      object.email,
      specifiedType: const FullType.nullable(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(MeStatusEnum),
    );
    yield r'age_confirmed';
    yield serializers.serialize(
      object.ageConfirmed,
      specifiedType: const FullType(bool),
    );
    yield r'onboarded';
    yield serializers.serialize(
      object.onboarded,
      specifiedType: const FullType(bool),
    );
    yield r'handle_changeable_at';
    yield object.handleChangeableAt == null ? null : serializers.serialize(
      object.handleChangeableAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'sign_in_methods';
    yield serializers.serialize(
      object.signInMethods,
      specifiedType: const FullType(BuiltList, [FullType(MeSignInMethodsEnum)]),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Me object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'handle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.handle = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'bio':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.bio = valueDes;
          break;
        case r'photo_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.photoUrl = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.email = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MeStatusEnum),
          ) as MeStatusEnum;
          result.status = valueDes;
          break;
        case r'age_confirmed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.ageConfirmed = valueDes;
          break;
        case r'onboarded':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.onboarded = valueDes;
          break;
        case r'handle_changeable_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.handleChangeableAt = valueDes;
          break;
        case r'sign_in_methods':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(MeSignInMethodsEnum)]),
          ) as BuiltList<MeSignInMethodsEnum>;
          result.signInMethods.replace(valueDes);
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Me deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MeBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class MeStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'active')
  static const MeStatusEnum active = _$meStatusEnum_active;
  @BuiltValueEnumConst(wireName: r'suspended')
  static const MeStatusEnum suspended = _$meStatusEnum_suspended;
  @BuiltValueEnumConst(wireName: r'deleted')
  static const MeStatusEnum deleted = _$meStatusEnum_deleted;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const MeStatusEnum unknownDefaultOpenApi = _$meStatusEnum_unknownDefaultOpenApi;

  static Serializer<MeStatusEnum> get serializer => _$meStatusEnumSerializer;

  const MeStatusEnum._(String name): super(name);

  static BuiltSet<MeStatusEnum> get values => _$meStatusEnumValues;
  static MeStatusEnum valueOf(String name) => _$meStatusEnumValueOf(name);
}

class MeSignInMethodsEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'google')
  static const MeSignInMethodsEnum google = _$meSignInMethodsEnum_google;
  @BuiltValueEnumConst(wireName: r'apple')
  static const MeSignInMethodsEnum apple = _$meSignInMethodsEnum_apple;
  @BuiltValueEnumConst(wireName: r'email')
  static const MeSignInMethodsEnum email = _$meSignInMethodsEnum_email;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const MeSignInMethodsEnum unknownDefaultOpenApi = _$meSignInMethodsEnum_unknownDefaultOpenApi;

  static Serializer<MeSignInMethodsEnum> get serializer => _$meSignInMethodsEnumSerializer;

  const MeSignInMethodsEnum._(String name): super(name);

  static BuiltSet<MeSignInMethodsEnum> get values => _$meSignInMethodsEnumValues;
  static MeSignInMethodsEnum valueOf(String name) => _$meSignInMethodsEnumValueOf(name);
}

