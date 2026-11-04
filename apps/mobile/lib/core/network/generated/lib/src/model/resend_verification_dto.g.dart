// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resend_verification_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ResendVerificationDtoCWProxy {
  ResendVerificationDto email(String email);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResendVerificationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResendVerificationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ResendVerificationDto call({String email});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfResendVerificationDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfResendVerificationDto.copyWith.fieldName(...)`
class _$ResendVerificationDtoCWProxyImpl
    implements _$ResendVerificationDtoCWProxy {
  const _$ResendVerificationDtoCWProxyImpl(this._value);

  final ResendVerificationDto _value;

  @override
  ResendVerificationDto email(String email) => this(email: email);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResendVerificationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResendVerificationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ResendVerificationDto call({Object? email = const $CopyWithPlaceholder()}) {
    return ResendVerificationDto(
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
    );
  }
}

extension $ResendVerificationDtoCopyWith on ResendVerificationDto {
  /// Returns a callable class that can be used as follows: `instanceOfResendVerificationDto.copyWith(...)` or like so:`instanceOfResendVerificationDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ResendVerificationDtoCWProxy get copyWith =>
      _$ResendVerificationDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResendVerificationDto _$ResendVerificationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ResendVerificationDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['email']);
  final val = ResendVerificationDto(
    email: $checkedConvert('email', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ResendVerificationDtoToJson(
  ResendVerificationDto instance,
) => <String, dynamic>{'email': instance.email};
