// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reauthentication_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReauthenticationDtoCWProxy {
  ReauthenticationDto password(String? password);

  ReauthenticationDto confirmationCode(String? confirmationCode);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReauthenticationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReauthenticationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ReauthenticationDto call({String? password, String? confirmationCode});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfReauthenticationDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfReauthenticationDto.copyWith.fieldName(...)`
class _$ReauthenticationDtoCWProxyImpl implements _$ReauthenticationDtoCWProxy {
  const _$ReauthenticationDtoCWProxyImpl(this._value);

  final ReauthenticationDto _value;

  @override
  ReauthenticationDto password(String? password) => this(password: password);

  @override
  ReauthenticationDto confirmationCode(String? confirmationCode) =>
      this(confirmationCode: confirmationCode);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReauthenticationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReauthenticationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ReauthenticationDto call({
    Object? password = const $CopyWithPlaceholder(),
    Object? confirmationCode = const $CopyWithPlaceholder(),
  }) {
    return ReauthenticationDto(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      confirmationCode: confirmationCode == const $CopyWithPlaceholder()
          ? _value.confirmationCode
          // ignore: cast_nullable_to_non_nullable
          : confirmationCode as String?,
    );
  }
}

extension $ReauthenticationDtoCopyWith on ReauthenticationDto {
  /// Returns a callable class that can be used as follows: `instanceOfReauthenticationDto.copyWith(...)` or like so:`instanceOfReauthenticationDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReauthenticationDtoCWProxy get copyWith =>
      _$ReauthenticationDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReauthenticationDto _$ReauthenticationDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReauthenticationDto', json, ($checkedConvert) {
      final val = ReauthenticationDto(
        password: $checkedConvert('password', (v) => v as String?),
        confirmationCode: $checkedConvert(
          'confirmationCode',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReauthenticationDtoToJson(
  ReauthenticationDto instance,
) => <String, dynamic>{
  'password': ?instance.password,
  'confirmationCode': ?instance.confirmationCode,
};
