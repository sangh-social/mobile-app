//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'handle_availability.g.dart';

/// HandleAvailability
///
/// Properties:
/// * [available] 
/// * [valid] - False when the handle breaks the format rules
@BuiltValue()
abstract class HandleAvailability implements Built<HandleAvailability, HandleAvailabilityBuilder> {
  @BuiltValueField(wireName: r'available')
  bool get available;

  /// False when the handle breaks the format rules
  @BuiltValueField(wireName: r'valid')
  bool get valid;

  HandleAvailability._();

  factory HandleAvailability([void updates(HandleAvailabilityBuilder b)]) = _$HandleAvailability;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HandleAvailabilityBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HandleAvailability> get serializer => _$HandleAvailabilitySerializer();
}

class _$HandleAvailabilitySerializer implements PrimitiveSerializer<HandleAvailability> {
  @override
  final Iterable<Type> types = const [HandleAvailability, _$HandleAvailability];

  @override
  final String wireName = r'HandleAvailability';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HandleAvailability object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'available';
    yield serializers.serialize(
      object.available,
      specifiedType: const FullType(bool),
    );
    yield r'valid';
    yield serializers.serialize(
      object.valid,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HandleAvailability object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HandleAvailabilityBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'available':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.available = valueDes;
          break;
        case r'valid':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.valid = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HandleAvailability deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HandleAvailabilityBuilder();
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


