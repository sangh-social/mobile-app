//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sangh_api/src/model/me.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sign_in_response.g.dart';

/// The fields of TokenPair, repeated because allOf generates poor Dart code, plus the user
///
/// Properties:
/// * [accessToken] - Bearer token, valid for 15 minutes
/// * [refreshToken] - Valid for 30 days; replaced on every use
/// * [accessTokenExpiresAt] 
/// * [user] 
/// * [onboardingRequired] - True until age, handle and name are all set
/// * [restored] - True when this sign-in brought back a deleted account (\"Welcome back\")
@BuiltValue()
abstract class SignInResponse implements Built<SignInResponse, SignInResponseBuilder> {
  /// Bearer token, valid for 15 minutes
  @BuiltValueField(wireName: r'access_token')
  String get accessToken;

  /// Valid for 30 days; replaced on every use
  @BuiltValueField(wireName: r'refresh_token')
  String get refreshToken;

  @BuiltValueField(wireName: r'access_token_expires_at')
  DateTime get accessTokenExpiresAt;

  @BuiltValueField(wireName: r'user')
  Me get user;

  /// True until age, handle and name are all set
  @BuiltValueField(wireName: r'onboarding_required')
  bool get onboardingRequired;

  /// True when this sign-in brought back a deleted account (\"Welcome back\")
  @BuiltValueField(wireName: r'restored')
  bool get restored;

  SignInResponse._();

  factory SignInResponse([void updates(SignInResponseBuilder b)]) = _$SignInResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SignInResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SignInResponse> get serializer => _$SignInResponseSerializer();
}

class _$SignInResponseSerializer implements PrimitiveSerializer<SignInResponse> {
  @override
  final Iterable<Type> types = const [SignInResponse, _$SignInResponse];

  @override
  final String wireName = r'SignInResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SignInResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'access_token';
    yield serializers.serialize(
      object.accessToken,
      specifiedType: const FullType(String),
    );
    yield r'refresh_token';
    yield serializers.serialize(
      object.refreshToken,
      specifiedType: const FullType(String),
    );
    yield r'access_token_expires_at';
    yield serializers.serialize(
      object.accessTokenExpiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'user';
    yield serializers.serialize(
      object.user,
      specifiedType: const FullType(Me),
    );
    yield r'onboarding_required';
    yield serializers.serialize(
      object.onboardingRequired,
      specifiedType: const FullType(bool),
    );
    yield r'restored';
    yield serializers.serialize(
      object.restored,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SignInResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SignInResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'access_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accessToken = valueDes;
          break;
        case r'refresh_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.refreshToken = valueDes;
          break;
        case r'access_token_expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.accessTokenExpiresAt = valueDes;
          break;
        case r'user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Me),
          ) as Me;
          result.user.replace(valueDes);
          break;
        case r'onboarding_required':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.onboardingRequired = valueDes;
          break;
        case r'restored':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.restored = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SignInResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SignInResponseBuilder();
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


