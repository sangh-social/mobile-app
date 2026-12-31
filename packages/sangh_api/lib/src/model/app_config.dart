//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:sangh_api/src/model/app_versions.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'app_config.g.dart';

/// AppConfig
///
/// Properties:
/// * [android] 
/// * [ios] 
@BuiltValue()
abstract class AppConfig implements Built<AppConfig, AppConfigBuilder> {
  @BuiltValueField(wireName: r'android')
  AppVersions get android;

  @BuiltValueField(wireName: r'ios')
  AppVersions get ios;

  AppConfig._();

  factory AppConfig([void updates(AppConfigBuilder b)]) = _$AppConfig;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AppConfigBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AppConfig> get serializer => _$AppConfigSerializer();
}

class _$AppConfigSerializer implements PrimitiveSerializer<AppConfig> {
  @override
  final Iterable<Type> types = const [AppConfig, _$AppConfig];

  @override
  final String wireName = r'AppConfig';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AppConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'android';
    yield serializers.serialize(
      object.android,
      specifiedType: const FullType(AppVersions),
    );
    yield r'ios';
    yield serializers.serialize(
      object.ios,
      specifiedType: const FullType(AppVersions),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AppConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AppConfigBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'android':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AppVersions),
          ) as AppVersions;
          result.android.replace(valueDes);
          break;
        case r'ios':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AppVersions),
          ) as AppVersions;
          result.ios.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AppConfig deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AppConfigBuilder();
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


