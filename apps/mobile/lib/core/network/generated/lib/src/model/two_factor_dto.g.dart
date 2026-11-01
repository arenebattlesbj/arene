// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'two_factor_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TwoFactorDtoCWProxy {
  TwoFactorDto password(String? password);

  TwoFactorDto confirmationCode(String? confirmationCode);

  TwoFactorDto enabled(bool enabled);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TwoFactorDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TwoFactorDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TwoFactorDto call({String? password, String? confirmationCode, bool enabled});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTwoFactorDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTwoFactorDto.copyWith.fieldName(...)`
class _$TwoFactorDtoCWProxyImpl implements _$TwoFactorDtoCWProxy {
  const _$TwoFactorDtoCWProxyImpl(this._value);

  final TwoFactorDto _value;

  @override
  TwoFactorDto password(String? password) => this(password: password);

  @override
  TwoFactorDto confirmationCode(String? confirmationCode) =>
      this(confirmationCode: confirmationCode);

  @override
  TwoFactorDto enabled(bool enabled) => this(enabled: enabled);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TwoFactorDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TwoFactorDto(...).copyWith(id: 12, name: "My name")
  /// ````
  TwoFactorDto call({
    Object? password = const $CopyWithPlaceholder(),
    Object? confirmationCode = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
  }) {
    return TwoFactorDto(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      confirmationCode: confirmationCode == const $CopyWithPlaceholder()
          ? _value.confirmationCode
          // ignore: cast_nullable_to_non_nullable
          : confirmationCode as String?,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
    );
  }
}

extension $TwoFactorDtoCopyWith on TwoFactorDto {
  /// Returns a callable class that can be used as follows: `instanceOfTwoFactorDto.copyWith(...)` or like so:`instanceOfTwoFactorDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TwoFactorDtoCWProxy get copyWith => _$TwoFactorDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TwoFactorDto _$TwoFactorDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TwoFactorDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['enabled']);
      final val = TwoFactorDto(
        password: $checkedConvert('password', (v) => v as String?),
        confirmationCode: $checkedConvert(
          'confirmationCode',
          (v) => v as String?,
        ),
        enabled: $checkedConvert('enabled', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$TwoFactorDtoToJson(TwoFactorDto instance) =>
    <String, dynamic>{
      'password': ?instance.password,
      'confirmationCode': ?instance.confirmationCode,
      'enabled': instance.enabled,
    };
