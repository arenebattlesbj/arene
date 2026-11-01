// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller_login201_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuthControllerLogin201ResponseCWProxy {
  AuthControllerLogin201Response accessToken(String accessToken);

  AuthControllerLogin201Response refreshToken(String refreshToken);

  AuthControllerLogin201Response expiresIn(int expiresIn);

  AuthControllerLogin201Response requiresTwoFactor(bool requiresTwoFactor);

  AuthControllerLogin201Response challengeId(String challengeId);

  AuthControllerLogin201Response emailMasked(String emailMasked);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthControllerLogin201Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthControllerLogin201Response(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthControllerLogin201Response call({
    String accessToken,
    String refreshToken,
    int expiresIn,
    bool requiresTwoFactor,
    String challengeId,
    String emailMasked,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuthControllerLogin201Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuthControllerLogin201Response.copyWith.fieldName(...)`
class _$AuthControllerLogin201ResponseCWProxyImpl
    implements _$AuthControllerLogin201ResponseCWProxy {
  const _$AuthControllerLogin201ResponseCWProxyImpl(this._value);

  final AuthControllerLogin201Response _value;

  @override
  AuthControllerLogin201Response accessToken(String accessToken) =>
      this(accessToken: accessToken);

  @override
  AuthControllerLogin201Response refreshToken(String refreshToken) =>
      this(refreshToken: refreshToken);

  @override
  AuthControllerLogin201Response expiresIn(int expiresIn) =>
      this(expiresIn: expiresIn);

  @override
  AuthControllerLogin201Response requiresTwoFactor(bool requiresTwoFactor) =>
      this(requiresTwoFactor: requiresTwoFactor);

  @override
  AuthControllerLogin201Response challengeId(String challengeId) =>
      this(challengeId: challengeId);

  @override
  AuthControllerLogin201Response emailMasked(String emailMasked) =>
      this(emailMasked: emailMasked);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthControllerLogin201Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthControllerLogin201Response(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthControllerLogin201Response call({
    Object? accessToken = const $CopyWithPlaceholder(),
    Object? refreshToken = const $CopyWithPlaceholder(),
    Object? expiresIn = const $CopyWithPlaceholder(),
    Object? requiresTwoFactor = const $CopyWithPlaceholder(),
    Object? challengeId = const $CopyWithPlaceholder(),
    Object? emailMasked = const $CopyWithPlaceholder(),
  }) {
    return AuthControllerLogin201Response(
      accessToken: accessToken == const $CopyWithPlaceholder()
          ? _value.accessToken
          // ignore: cast_nullable_to_non_nullable
          : accessToken as String,
      refreshToken: refreshToken == const $CopyWithPlaceholder()
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String,
      expiresIn: expiresIn == const $CopyWithPlaceholder()
          ? _value.expiresIn
          // ignore: cast_nullable_to_non_nullable
          : expiresIn as int,
      requiresTwoFactor: requiresTwoFactor == const $CopyWithPlaceholder()
          ? _value.requiresTwoFactor
          // ignore: cast_nullable_to_non_nullable
          : requiresTwoFactor as bool,
      challengeId: challengeId == const $CopyWithPlaceholder()
          ? _value.challengeId
          // ignore: cast_nullable_to_non_nullable
          : challengeId as String,
      emailMasked: emailMasked == const $CopyWithPlaceholder()
          ? _value.emailMasked
          // ignore: cast_nullable_to_non_nullable
          : emailMasked as String,
    );
  }
}

extension $AuthControllerLogin201ResponseCopyWith
    on AuthControllerLogin201Response {
  /// Returns a callable class that can be used as follows: `instanceOfAuthControllerLogin201Response.copyWith(...)` or like so:`instanceOfAuthControllerLogin201Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuthControllerLogin201ResponseCWProxy get copyWith =>
      _$AuthControllerLogin201ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthControllerLogin201Response _$AuthControllerLogin201ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AuthControllerLogin201Response', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'accessToken',
      'refreshToken',
      'expiresIn',
      'requiresTwoFactor',
      'challengeId',
      'emailMasked',
    ],
  );
  final val = AuthControllerLogin201Response(
    accessToken: $checkedConvert('accessToken', (v) => v as String),
    refreshToken: $checkedConvert('refreshToken', (v) => v as String),
    expiresIn: $checkedConvert('expiresIn', (v) => (v as num).toInt()),
    requiresTwoFactor: $checkedConvert('requiresTwoFactor', (v) => v as bool),
    challengeId: $checkedConvert('challengeId', (v) => v as String),
    emailMasked: $checkedConvert('emailMasked', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AuthControllerLogin201ResponseToJson(
  AuthControllerLogin201Response instance,
) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'refreshToken': instance.refreshToken,
  'expiresIn': instance.expiresIn,
  'requiresTwoFactor': instance.requiresTwoFactor,
  'challengeId': instance.challengeId,
  'emailMasked': instance.emailMasked,
};
