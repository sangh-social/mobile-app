//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'apple_sign_in_request.g.dart';

/// AppleSignInRequest
///
/// Properties:
/// * [identityToken] 
/// * [authorizationCode] 
/// * [nonce] - The random value the app created for this sign-in, unhashed. The app gives the provider its SHA-256 hash (lowercase hex), and the server compares that hash with the one in the token, so a stolen token cannot be replayed. 
/// * [fullName] 
@BuiltValue()
abstract class AppleSignInRequest implements Built<AppleSignInRequest, AppleSignInRequestBuilder> {
  @BuiltValueField(wireName: r'identity_token')
  String get identityToken;

  @BuiltValueField(wireName: r'authorization_code')
  String get authorizationCode;

  /// The random value the app created for this sign-in, unhashed. The app gives the provider its SHA-256 hash (lowercase hex), and the server compares that hash with the one in the token, so a stolen token cannot be replayed. 
  @BuiltValueField(wireName: r'nonce')
  String get nonce;

  @BuiltValueField(wireName: r'full_name')
  String? get fullName;

  AppleSignInRequest._();

  factory AppleSignInRequest([void updates(AppleSignInRequestBuilder b)]) = _$AppleSignInRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AppleSignInRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AppleSignInRequest> get serializer => _$AppleSignInRequestSerializer();
}

class _$AppleSignInRequestSerializer implements PrimitiveSerializer<AppleSignInRequest> {
  @override
  final Iterable<Type> types = const [AppleSignInRequest, _$AppleSignInRequest];

  @override
  final String wireName = r'AppleSignInRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AppleSignInRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'identity_token';
    yield serializers.serialize(
      object.identityToken,
      specifiedType: const FullType(String),
    );
    yield r'authorization_code';
    yield serializers.serialize(
      object.authorizationCode,
      specifiedType: const FullType(String),
    );
    yield r'nonce';
    yield serializers.serialize(
      object.nonce,
      specifiedType: const FullType(String),
    );
    if (object.fullName != null) {
      yield r'full_name';
      yield serializers.serialize(
        object.fullName,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AppleSignInRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AppleSignInRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'identity_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.identityToken = valueDes;
          break;
        case r'authorization_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.authorizationCode = valueDes;
          break;
        case r'nonce':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.nonce = valueDes;
          break;
        case r'full_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.fullName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AppleSignInRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AppleSignInRequestBuilder();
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


