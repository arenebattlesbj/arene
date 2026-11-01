// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'email_change_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EmailChangeDtoCWProxy {
  EmailChangeDto password(String? password);

  EmailChangeDto confirmationCode(String? confirmationCode);

  EmailChangeDto email(String email);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EmailChangeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EmailChangeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  EmailChangeDto call({
    String? password,
    String? confirmationCode,
    String email,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEmailChangeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEmailChangeDto.copyWith.fieldName(...)`
class _$EmailChangeDtoCWProxyImpl implements _$EmailChangeDtoCWProxy {
  const _$EmailChangeDtoCWProxyImpl(this._value);

  final EmailChangeDto _value;

  @override
  EmailChangeDto password(String? password) => this(password: password);

  @override
  EmailChangeDto confirmationCode(String? confirmationCode) =>
      this(confirmationCode: confirmationCode);

  @override
  EmailChangeDto email(String email) => this(email: email);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EmailChangeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EmailChangeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  EmailChangeDto call({
    Object? password = const $CopyWithPlaceholder(),
    Object? confirmationCode = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
  }) {
    return EmailChangeDto(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      confirmationCode: confirmationCode == const $CopyWithPlaceholder()
          ? _value.confirmationCode
          // ignore: cast_nullable_to_non_nullable
          : confirmationCode as String?,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
    );
  }
}

extension $EmailChangeDtoCopyWith on EmailChangeDto {
  /// Returns a callable class that can be used as follows: `instanceOfEmailChangeDto.copyWith(...)` or like so:`instanceOfEmailChangeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EmailChangeDtoCWProxy get copyWith => _$EmailChangeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmailChangeDto _$EmailChangeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EmailChangeDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['email']);
      final val = EmailChangeDto(
        password: $checkedConvert('password', (v) => v as String?),
        confirmationCode: $checkedConvert(
          'confirmationCode',
          (v) => v as String?,
        ),
        email: $checkedConvert('email', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$EmailChangeDtoToJson(EmailChangeDto instance) =>
    <String, dynamic>{
      'password': ?instance.password,
      'confirmationCode': ?instance.confirmationCode,
      'email': instance.email,
    };
