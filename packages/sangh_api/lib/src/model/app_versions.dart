//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'app_versions.g.dart';

/// AppVersions
///
/// Properties:
/// * [minVersion] - Below this, the app blocks until the user updates
/// * [latestVersion] - Below this, the app offers an update the user can dismiss
@BuiltValue()
abstract class AppVersions implements Built<AppVersions, AppVersionsBuilder> {
  /// Below this, the app blocks until the user updates
  @BuiltValueField(wireName: r'min_version')
  String get minVersion;

  /// Below this, the app offers an update the user can dismiss
  @BuiltValueField(wireName: r'latest_version')
  String get latestVersion;

  AppVersions._();

  factory AppVersions([void updates(AppVersionsBuilder b)]) = _$AppVersions;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AppVersionsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AppVersions> get serializer => _$AppVersionsSerializer();
}

class _$AppVersionsSerializer implements PrimitiveSerializer<AppVersions> {
  @override
  final Iterable<Type> types = const [AppVersions, _$AppVersions];

  @override
  final String wireName = r'AppVersions';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AppVersions object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'min_version';
    yield serializers.serialize(
      object.minVersion,
      specifiedType: const FullType(String),
    );
    yield r'latest_version';
    yield serializers.serialize(
      object.latestVersion,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AppVersions object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AppVersionsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'min_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.minVersion = valueDes;
          break;
        case r'latest_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.latestVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AppVersions deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AppVersionsBuilder();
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


