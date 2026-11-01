// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_push_token_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegisterPushTokenDtoCWProxy {
  RegisterPushTokenDto token(String token);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterPushTokenDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterPushTokenDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterPushTokenDto call({String token});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegisterPushTokenDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegisterPushTokenDto.copyWith.fieldName(...)`
class _$RegisterPushTokenDtoCWProxyImpl
    implements _$RegisterPushTokenDtoCWProxy {
  const _$RegisterPushTokenDtoCWProxyImpl(this._value);

  final RegisterPushTokenDto _value;

  @override
  RegisterPushTokenDto token(String token) => this(token: token);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegisterPushTokenDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegisterPushTokenDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RegisterPushTokenDto call({Object? token = const $CopyWithPlaceholder()}) {
    return RegisterPushTokenDto(
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
    );
  }
}

extension $RegisterPushTokenDtoCopyWith on RegisterPushTokenDto {
  /// Returns a callable class that can be used as follows: `instanceOfRegisterPushTokenDto.copyWith(...)` or like so:`instanceOfRegisterPushTokenDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegisterPushTokenDtoCWProxy get copyWith =>
      _$RegisterPushTokenDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterPushTokenDto _$RegisterPushTokenDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RegisterPushTokenDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['token']);
  final val = RegisterPushTokenDto(
    token: $checkedConvert('token', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$RegisterPushTokenDtoToJson(
  RegisterPushTokenDto instance,
) => <String, dynamic>{'token': instance.token};
