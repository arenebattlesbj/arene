// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_change_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PasswordChangeDtoCWProxy {
  PasswordChangeDto password(String? password);

  PasswordChangeDto confirmationCode(String? confirmationCode);

  PasswordChangeDto newPassword(String newPassword);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PasswordChangeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PasswordChangeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PasswordChangeDto call({
    String? password,
    String? confirmationCode,
    String newPassword,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPasswordChangeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPasswordChangeDto.copyWith.fieldName(...)`
class _$PasswordChangeDtoCWProxyImpl implements _$PasswordChangeDtoCWProxy {
  const _$PasswordChangeDtoCWProxyImpl(this._value);

  final PasswordChangeDto _value;

  @override
  PasswordChangeDto password(String? password) => this(password: password);

  @override
  PasswordChangeDto confirmationCode(String? confirmationCode) =>
      this(confirmationCode: confirmationCode);

  @override
  PasswordChangeDto newPassword(String newPassword) =>
      this(newPassword: newPassword);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PasswordChangeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PasswordChangeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PasswordChangeDto call({
    Object? password = const $CopyWithPlaceholder(),
    Object? confirmationCode = const $CopyWithPlaceholder(),
    Object? newPassword = const $CopyWithPlaceholder(),
  }) {
    return PasswordChangeDto(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      confirmationCode: confirmationCode == const $CopyWithPlaceholder()
          ? _value.confirmationCode
          // ignore: cast_nullable_to_non_nullable
          : confirmationCode as String?,
      newPassword: newPassword == const $CopyWithPlaceholder()
          ? _value.newPassword
          // ignore: cast_nullable_to_non_nullable
          : newPassword as String,
    );
  }
}

extension $PasswordChangeDtoCopyWith on PasswordChangeDto {
  /// Returns a callable class that can be used as follows: `instanceOfPasswordChangeDto.copyWith(...)` or like so:`instanceOfPasswordChangeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PasswordChangeDtoCWProxy get copyWith =>
      _$PasswordChangeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordChangeDto _$PasswordChangeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PasswordChangeDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['newPassword']);
      final val = PasswordChangeDto(
        password: $checkedConvert('password', (v) => v as String?),
        confirmationCode: $checkedConvert(
          'confirmationCode',
          (v) => v as String?,
        ),
        newPassword: $checkedConvert('newPassword', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PasswordChangeDtoToJson(PasswordChangeDto instance) =>
    <String, dynamic>{
      'password': ?instance.password,
      'confirmationCode': ?instance.confirmationCode,
      'newPassword': instance.newPassword,
    };
