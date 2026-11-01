// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restore_account_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RestoreAccountDtoCWProxy {
  RestoreAccountDto email(String email);

  RestoreAccountDto password(String password);

  RestoreAccountDto deviceKey(String deviceKey);

  RestoreAccountDto platform(RestoreAccountDtoPlatformEnum? platform);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RestoreAccountDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RestoreAccountDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RestoreAccountDto call({
    String email,
    String password,
    String deviceKey,
    RestoreAccountDtoPlatformEnum? platform,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRestoreAccountDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRestoreAccountDto.copyWith.fieldName(...)`
class _$RestoreAccountDtoCWProxyImpl implements _$RestoreAccountDtoCWProxy {
  const _$RestoreAccountDtoCWProxyImpl(this._value);

  final RestoreAccountDto _value;

  @override
  RestoreAccountDto email(String email) => this(email: email);

  @override
  RestoreAccountDto password(String password) => this(password: password);

  @override
  RestoreAccountDto deviceKey(String deviceKey) => this(deviceKey: deviceKey);

  @override
  RestoreAccountDto platform(RestoreAccountDtoPlatformEnum? platform) =>
      this(platform: platform);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RestoreAccountDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RestoreAccountDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RestoreAccountDto call({
    Object? email = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? deviceKey = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
  }) {
    return RestoreAccountDto(
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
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
          : platform as RestoreAccountDtoPlatformEnum?,
    );
  }
}

extension $RestoreAccountDtoCopyWith on RestoreAccountDto {
  /// Returns a callable class that can be used as follows: `instanceOfRestoreAccountDto.copyWith(...)` or like so:`instanceOfRestoreAccountDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RestoreAccountDtoCWProxy get copyWith =>
      _$RestoreAccountDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestoreAccountDto _$RestoreAccountDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RestoreAccountDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['email', 'password', 'deviceKey']);
      final val = RestoreAccountDto(
        email: $checkedConvert('email', (v) => v as String),
        password: $checkedConvert('password', (v) => v as String),
        deviceKey: $checkedConvert('deviceKey', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecodeNullable(_$RestoreAccountDtoPlatformEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RestoreAccountDtoToJson(RestoreAccountDto instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'deviceKey': instance.deviceKey,
      'platform': ?_$RestoreAccountDtoPlatformEnumEnumMap[instance.platform],
    };

const _$RestoreAccountDtoPlatformEnumEnumMap = {
  RestoreAccountDtoPlatformEnum.android: 'android',
  RestoreAccountDtoPlatformEnum.ios: 'ios',
  RestoreAccountDtoPlatformEnum.web: 'web',
};
