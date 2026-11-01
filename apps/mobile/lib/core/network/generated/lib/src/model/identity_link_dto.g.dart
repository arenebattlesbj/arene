// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'identity_link_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IdentityLinkDtoCWProxy {
  IdentityLinkDto password(String? password);

  IdentityLinkDto confirmationCode(String? confirmationCode);

  IdentityLinkDto token(String token);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IdentityLinkDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IdentityLinkDto(...).copyWith(id: 12, name: "My name")
  /// ````
  IdentityLinkDto call({
    String? password,
    String? confirmationCode,
    String token,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIdentityLinkDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIdentityLinkDto.copyWith.fieldName(...)`
class _$IdentityLinkDtoCWProxyImpl implements _$IdentityLinkDtoCWProxy {
  const _$IdentityLinkDtoCWProxyImpl(this._value);

  final IdentityLinkDto _value;

  @override
  IdentityLinkDto password(String? password) => this(password: password);

  @override
  IdentityLinkDto confirmationCode(String? confirmationCode) =>
      this(confirmationCode: confirmationCode);

  @override
  IdentityLinkDto token(String token) => this(token: token);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IdentityLinkDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IdentityLinkDto(...).copyWith(id: 12, name: "My name")
  /// ````
  IdentityLinkDto call({
    Object? password = const $CopyWithPlaceholder(),
    Object? confirmationCode = const $CopyWithPlaceholder(),
    Object? token = const $CopyWithPlaceholder(),
  }) {
    return IdentityLinkDto(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      confirmationCode: confirmationCode == const $CopyWithPlaceholder()
          ? _value.confirmationCode
          // ignore: cast_nullable_to_non_nullable
          : confirmationCode as String?,
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
    );
  }
}

extension $IdentityLinkDtoCopyWith on IdentityLinkDto {
  /// Returns a callable class that can be used as follows: `instanceOfIdentityLinkDto.copyWith(...)` or like so:`instanceOfIdentityLinkDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IdentityLinkDtoCWProxy get copyWith => _$IdentityLinkDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IdentityLinkDto _$IdentityLinkDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IdentityLinkDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['token']);
      final val = IdentityLinkDto(
        password: $checkedConvert('password', (v) => v as String?),
        confirmationCode: $checkedConvert(
          'confirmationCode',
          (v) => v as String?,
        ),
        token: $checkedConvert('token', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$IdentityLinkDtoToJson(IdentityLinkDto instance) =>
    <String, dynamic>{
      'password': ?instance.password,
      'confirmationCode': ?instance.confirmationCode,
      'token': instance.token,
    };
