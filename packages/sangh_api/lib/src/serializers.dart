//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:sangh_api/src/date_serializer.dart';
import 'package:sangh_api/src/model/date.dart';

import 'package:sangh_api/src/model/app_config.dart';
import 'package:sangh_api/src/model/app_versions.dart';
import 'package:sangh_api/src/model/apple_sign_in_request.dart';
import 'package:sangh_api/src/model/confirm_age_request.dart';
import 'package:sangh_api/src/model/delete_me_request.dart';
import 'package:sangh_api/src/model/email_start_request.dart';
import 'package:sangh_api/src/model/email_verify_request.dart';
import 'package:sangh_api/src/model/error.dart';
import 'package:sangh_api/src/model/error_body.dart';
import 'package:sangh_api/src/model/google_sign_in_request.dart';
import 'package:sangh_api/src/model/handle_availability.dart';
import 'package:sangh_api/src/model/health.dart';
import 'package:sangh_api/src/model/me.dart';
import 'package:sangh_api/src/model/me_response.dart';
import 'package:sangh_api/src/model/refresh_request.dart';
import 'package:sangh_api/src/model/register_device_request.dart';
import 'package:sangh_api/src/model/sign_in_response.dart';
import 'package:sangh_api/src/model/token_pair.dart';
import 'package:sangh_api/src/model/update_me_request.dart';

part 'serializers.g.dart';

@SerializersFor([
  AppConfig,
  AppVersions,
  AppleSignInRequest,
  ConfirmAgeRequest,
  DeleteMeRequest,
  EmailStartRequest,
  EmailVerifyRequest,
  Error,
  ErrorBody,
  GoogleSignInRequest,
  HandleAvailability,
  Health,
  Me,
  MeResponse,
  RefreshRequest,
  RegisterDeviceRequest,
  SignInResponse,
  TokenPair,
  UpdateMeRequest,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
        () => MapBuilder<String, JsonObject?>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(String)]),
        () => ListBuilder<String>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
