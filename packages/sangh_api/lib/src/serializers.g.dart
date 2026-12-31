// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers =
    (Serializers().toBuilder()
          ..add(AppConfig.serializer)
          ..add(AppVersions.serializer)
          ..add(AppleSignInRequest.serializer)
          ..add(ConfirmAgeRequest.serializer)
          ..add(DeleteMeRequest.serializer)
          ..add(DeleteMeRequestConfirmEnum.serializer)
          ..add(EmailStartRequest.serializer)
          ..add(EmailVerifyRequest.serializer)
          ..add(Error.serializer)
          ..add(ErrorBody.serializer)
          ..add(GoogleSignInRequest.serializer)
          ..add(HandleAvailability.serializer)
          ..add(Health.serializer)
          ..add(Me.serializer)
          ..add(MeResponse.serializer)
          ..add(MeSignInMethodsEnum.serializer)
          ..add(MeStatusEnum.serializer)
          ..add(RefreshRequest.serializer)
          ..add(RegisterDeviceRequest.serializer)
          ..add(RegisterDeviceRequestPlatformEnum.serializer)
          ..add(SignInResponse.serializer)
          ..add(TokenPair.serializer)
          ..add(UpdateMeRequest.serializer)
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(MeSignInMethodsEnum),
            ]),
            () => ListBuilder<MeSignInMethodsEnum>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          ))
        .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
