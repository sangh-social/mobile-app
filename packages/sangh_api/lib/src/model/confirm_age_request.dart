//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'confirm_age_request.g.dart';

/// ConfirmAgeRequest
///
/// Properties:
/// * [ageConfirmed] 
@BuiltValue()
abstract class ConfirmAgeRequest implements Built<ConfirmAgeRequest, ConfirmAgeRequestBuilder> {
  @BuiltValueField(wireName: r'age_confirmed')
  bool get ageConfirmed;

  ConfirmAgeRequest._();

  factory ConfirmAgeRequest([void updates(ConfirmAgeRequestBuilder b)]) = _$ConfirmAgeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConfirmAgeRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConfirmAgeRequest> get serializer => _$ConfirmAgeRequestSerializer();
}

class _$ConfirmAgeRequestSerializer implements PrimitiveSerializer<ConfirmAgeRequest> {
  @override
  final Iterable<Type> types = const [ConfirmAgeRequest, _$ConfirmAgeRequest];

  @override
  final String wireName = r'ConfirmAgeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConfirmAgeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'age_confirmed';
    yield serializers.serialize(
      object.ageConfirmed,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConfirmAgeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConfirmAgeRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'age_confirmed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.ageConfirmed = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConfirmAgeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConfirmAgeRequestBuilder();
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


