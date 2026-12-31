//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'delete_me_request.g.dart';

/// DeleteMeRequest
///
/// Properties:
/// * [confirm] 
/// * [withoutHandover] 
@BuiltValue()
abstract class DeleteMeRequest implements Built<DeleteMeRequest, DeleteMeRequestBuilder> {
  @BuiltValueField(wireName: r'confirm')
  DeleteMeRequestConfirmEnum get confirm;
  // enum confirmEnum {  DELETE,  };

  @BuiltValueField(wireName: r'without_handover')
  bool? get withoutHandover;

  DeleteMeRequest._();

  factory DeleteMeRequest([void updates(DeleteMeRequestBuilder b)]) = _$DeleteMeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DeleteMeRequestBuilder b) => b
      ..withoutHandover = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<DeleteMeRequest> get serializer => _$DeleteMeRequestSerializer();
}

class _$DeleteMeRequestSerializer implements PrimitiveSerializer<DeleteMeRequest> {
  @override
  final Iterable<Type> types = const [DeleteMeRequest, _$DeleteMeRequest];

  @override
  final String wireName = r'DeleteMeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DeleteMeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'confirm';
    yield serializers.serialize(
      object.confirm,
      specifiedType: const FullType(DeleteMeRequestConfirmEnum),
    );
    if (object.withoutHandover != null) {
      yield r'without_handover';
      yield serializers.serialize(
        object.withoutHandover,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DeleteMeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DeleteMeRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'confirm':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DeleteMeRequestConfirmEnum),
          ) as DeleteMeRequestConfirmEnum;
          result.confirm = valueDes;
          break;
        case r'without_handover':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.withoutHandover = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DeleteMeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DeleteMeRequestBuilder();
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


class DeleteMeRequestConfirmEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'DELETE')
  static const DeleteMeRequestConfirmEnum DELETE = _$deleteMeRequestConfirmEnum_DELETE;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const DeleteMeRequestConfirmEnum unknownDefaultOpenApi = _$deleteMeRequestConfirmEnum_unknownDefaultOpenApi;

  static Serializer<DeleteMeRequestConfirmEnum> get serializer => _$deleteMeRequestConfirmEnumSerializer;

  const DeleteMeRequestConfirmEnum._(String name): super(name);

  static BuiltSet<DeleteMeRequestConfirmEnum> get values => _$deleteMeRequestConfirmEnumValues;
  static DeleteMeRequestConfirmEnum valueOf(String name) => _$deleteMeRequestConfirmEnumValueOf(name);
}

