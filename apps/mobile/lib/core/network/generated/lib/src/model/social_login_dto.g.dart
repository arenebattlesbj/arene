// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_login_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SocialLoginDtoCWProxy {
  SocialLoginDto token(String token);

  SocialLoginDto deviceKey(String deviceKey);

  SocialLoginDto platform(SocialLoginDtoPlatformEnum? platform);

  SocialLoginDto deviceName(String? deviceName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SocialLoginDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SocialLoginDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SocialLoginDto call({
    String token,
    String deviceKey,
    SocialLoginDtoPlatformEnum? platform,
    String? deviceName,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSocialLoginDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSocialLoginDto.copyWith.fieldName(...)`
class _$SocialLoginDtoCWProxyImpl implements _$SocialLoginDtoCWProxy {
  const _$SocialLoginDtoCWProxyImpl(this._value);

  final SocialLoginDto _value;

  @override
  SocialLoginDto token(String token) => this(token: token);

  @override
  SocialLoginDto deviceKey(String deviceKey) => this(deviceKey: deviceKey);

  @override
  SocialLoginDto platform(SocialLoginDtoPlatformEnum? platform) =>
      this(platform: platform);

  @override
  SocialLoginDto deviceName(String? deviceName) => this(deviceName: deviceName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SocialLoginDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SocialLoginDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SocialLoginDto call({
    Object? token = const $CopyWithPlaceholder(),
    Object? deviceKey = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? deviceName = const $CopyWithPlaceholder(),
  }) {
    return SocialLoginDto(
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
      deviceKey: deviceKey == const $CopyWithPlaceholder()
          ? _value.deviceKey
          // ignore: cast_nullable_to_non_nullable
          : deviceKey as String,
      platform: platform == const $CopyWithPlaceholder()
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as SocialLoginDtoPlatformEnum?,
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
    );
  }
}

extension $SocialLoginDtoCopyWith on SocialLoginDto {
  /// Returns a callable class that can be used as follows: `instanceOfSocialLoginDto.copyWith(...)` or like so:`instanceOfSocialLoginDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SocialLoginDtoCWProxy get copyWith => _$SocialLoginDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SocialLoginDto _$SocialLoginDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SocialLoginDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['token', 'deviceKey']);
      final val = SocialLoginDto(
        token: $checkedConvert('token', (v) => v as String),
        deviceKey: $checkedConvert('deviceKey', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecodeNullable(_$SocialLoginDtoPlatformEnumEnumMap, v),
        ),
        deviceName: $checkedConvert('deviceName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SocialLoginDtoToJson(SocialLoginDto instance) =>
    <String, dynamic>{
      'token': instance.token,
      'deviceKey': instance.deviceKey,
      'platform': ?_$SocialLoginDtoPlatformEnumEnumMap[instance.platform],
      'deviceName': ?instance.deviceName,
    };

const _$SocialLoginDtoPlatformEnumEnumMap = {
  SocialLoginDtoPlatformEnum.android: 'android',
  SocialLoginDtoPlatformEnum.ios: 'ios',
  SocialLoginDtoPlatformEnum.web: 'web',
};
