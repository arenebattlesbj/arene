// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VerificationDtoCWProxy {
  VerificationDto email(String email);

  VerificationDto code(String code);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VerificationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VerificationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  VerificationDto call({String email, String code});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVerificationDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVerificationDto.copyWith.fieldName(...)`
class _$VerificationDtoCWProxyImpl implements _$VerificationDtoCWProxy {
  const _$VerificationDtoCWProxyImpl(this._value);

  final VerificationDto _value;

  @override
  VerificationDto email(String email) => this(email: email);

  @override
  VerificationDto code(String code) => this(code: code);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VerificationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VerificationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  VerificationDto call({
    Object? email = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return VerificationDto(
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $VerificationDtoCopyWith on VerificationDto {
  /// Returns a callable class that can be used as follows: `instanceOfVerificationDto.copyWith(...)` or like so:`instanceOfVerificationDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VerificationDtoCWProxy get copyWith => _$VerificationDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerificationDto _$VerificationDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VerificationDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['email', 'code']);
      final val = VerificationDto(
        email: $checkedConvert('email', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$VerificationDtoToJson(VerificationDto instance) =>
    <String, dynamic>{'email': instance.email, 'code': instance.code};
