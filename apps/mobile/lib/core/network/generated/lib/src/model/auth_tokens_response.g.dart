// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_tokens_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuthTokensResponseCWProxy {
  AuthTokensResponse accessToken(String accessToken);

  AuthTokensResponse refreshToken(String refreshToken);

  AuthTokensResponse expiresIn(int expiresIn);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthTokensResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthTokensResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthTokensResponse call({
    String accessToken,
    String refreshToken,
    int expiresIn,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuthTokensResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuthTokensResponse.copyWith.fieldName(...)`
class _$AuthTokensResponseCWProxyImpl implements _$AuthTokensResponseCWProxy {
  const _$AuthTokensResponseCWProxyImpl(this._value);

  final AuthTokensResponse _value;

  @override
  AuthTokensResponse accessToken(String accessToken) =>
      this(accessToken: accessToken);

  @override
  AuthTokensResponse refreshToken(String refreshToken) =>
      this(refreshToken: refreshToken);

  @override
  AuthTokensResponse expiresIn(int expiresIn) => this(expiresIn: expiresIn);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthTokensResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthTokensResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthTokensResponse call({
    Object? accessToken = const $CopyWithPlaceholder(),
    Object? refreshToken = const $CopyWithPlaceholder(),
    Object? expiresIn = const $CopyWithPlaceholder(),
  }) {
    return AuthTokensResponse(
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
    );
  }
}

extension $AuthTokensResponseCopyWith on AuthTokensResponse {
  /// Returns a callable class that can be used as follows: `instanceOfAuthTokensResponse.copyWith(...)` or like so:`instanceOfAuthTokensResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuthTokensResponseCWProxy get copyWith =>
      _$AuthTokensResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthTokensResponse _$AuthTokensResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuthTokensResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['accessToken', 'refreshToken', 'expiresIn'],
      );
      final val = AuthTokensResponse(
        accessToken: $checkedConvert('accessToken', (v) => v as String),
        refreshToken: $checkedConvert('refreshToken', (v) => v as String),
        expiresIn: $checkedConvert('expiresIn', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AuthTokensResponseToJson(AuthTokensResponse instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'expiresIn': instance.expiresIn,
    };
