// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegisterDtoCWProxy {
  RegisterDto email(String email);

  RegisterDto password(String password);

  RegisterDto pseudo(String pseudo);

  RegisterDto phone(String? phone);

  RegisterDto deviceKey(String deviceKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterDto call({
    String email,
    String password,
    String pseudo,
    String? phone,
    String deviceKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegisterDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegisterDto.copyWith.fieldName(...)`
class _$RegisterDtoCWProxyImpl implements _$RegisterDtoCWProxy {
  const _$RegisterDtoCWProxyImpl(this._value);

  final RegisterDto _value;

  @override
  RegisterDto email(String email) => this(email: email);

  @override
  RegisterDto password(String password) => this(password: password);

  @override
  RegisterDto pseudo(String pseudo) => this(pseudo: pseudo);

  @override
  RegisterDto phone(String? phone) => this(phone: phone);

  @override
  RegisterDto deviceKey(String deviceKey) => this(deviceKey: deviceKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterDto call({
    Object? email = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? pseudo = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? deviceKey = const $CopyWithPlaceholder(),
  }) {
    return RegisterDto(
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String,
      pseudo: pseudo == const $CopyWithPlaceholder()
          ? _value.pseudo
          // ignore: cast_nullable_to_non_nullable
          : pseudo as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      deviceKey: deviceKey == const $CopyWithPlaceholder()
          ? _value.deviceKey
          // ignore: cast_nullable_to_non_nullable
          : deviceKey as String,
    );
  }
}

extension $RegisterDtoCopyWith on RegisterDto {
  /// Returns a callable class that can be used as follows: `instanceOfRegisterDto.copyWith(...)` or like so:`instanceOfRegisterDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegisterDtoCWProxy get copyWith => _$RegisterDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterDto _$RegisterDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegisterDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['email', 'password', 'pseudo', 'deviceKey'],
      );
      final val = RegisterDto(
        email: $checkedConvert('email', (v) => v as String),
        password: $checkedConvert('password', (v) => v as String),
        pseudo: $checkedConvert('pseudo', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String?),
        deviceKey: $checkedConvert('deviceKey', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RegisterDtoToJson(RegisterDto instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'pseudo': instance.pseudo,
      'phone': ?instance.phone,
      'deviceKey': instance.deviceKey,
    };
