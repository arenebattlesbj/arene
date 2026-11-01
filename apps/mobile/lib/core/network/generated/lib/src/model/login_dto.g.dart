// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoginDtoCWProxy {
  LoginDto identifier(String identifier);

  LoginDto password(String password);

  LoginDto deviceKey(String deviceKey);

  LoginDto platform(LoginDtoPlatformEnum? platform);

  LoginDto deviceName(String? deviceName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginDto call({
    String identifier,
    String password,
    String deviceKey,
    LoginDtoPlatformEnum? platform,
    String? deviceName,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoginDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoginDto.copyWith.fieldName(...)`
class _$LoginDtoCWProxyImpl implements _$LoginDtoCWProxy {
  const _$LoginDtoCWProxyImpl(this._value);

  final LoginDto _value;

  @override
  LoginDto identifier(String identifier) => this(identifier: identifier);

  @override
  LoginDto password(String password) => this(password: password);

  @override
  LoginDto deviceKey(String deviceKey) => this(deviceKey: deviceKey);

  @override
  LoginDto platform(LoginDtoPlatformEnum? platform) => this(platform: platform);

  @override
  LoginDto deviceName(String? deviceName) => this(deviceName: deviceName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginDto call({
    Object? identifier = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? deviceKey = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? deviceName = const $CopyWithPlaceholder(),
  }) {
    return LoginDto(
      identifier: identifier == const $CopyWithPlaceholder()
          ? _value.identifier
          // ignore: cast_nullable_to_non_nullable
          : identifier as String,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String,
      deviceKey: deviceKey == const $CopyWithPlaceholder()
          ? _value.deviceKey
          // ignore: cast_nullable_to_non_nullable
          : deviceKey as String,
      platform: platform == const $CopyWithPlaceholder()
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as LoginDtoPlatformEnum?,
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
    );
  }
}

extension $LoginDtoCopyWith on LoginDto {
  /// Returns a callable class that can be used as follows: `instanceOfLoginDto.copyWith(...)` or like so:`instanceOfLoginDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoginDtoCWProxy get copyWith => _$LoginDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginDto _$LoginDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoginDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['identifier', 'password', 'deviceKey'],
      );
      final val = LoginDto(
        identifier: $checkedConvert('identifier', (v) => v as String),
        password: $checkedConvert('password', (v) => v as String),
        deviceKey: $checkedConvert('deviceKey', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecodeNullable(_$LoginDtoPlatformEnumEnumMap, v),
        ),
        deviceName: $checkedConvert('deviceName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LoginDtoToJson(LoginDto instance) => <String, dynamic>{
  'identifier': instance.identifier,
  'password': instance.password,
  'deviceKey': instance.deviceKey,
  'platform': ?_$LoginDtoPlatformEnumEnumMap[instance.platform],
  'deviceName': ?instance.deviceName,
};

const _$LoginDtoPlatformEnumEnumMap = {
  LoginDtoPlatformEnum.android: 'android',
  LoginDtoPlatformEnum.ios: 'ios',
  LoginDtoPlatformEnum.web: 'web',
};
