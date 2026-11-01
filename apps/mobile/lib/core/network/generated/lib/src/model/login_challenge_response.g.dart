// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_challenge_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoginChallengeResponseCWProxy {
  LoginChallengeResponse requiresTwoFactor(bool requiresTwoFactor);

  LoginChallengeResponse challengeId(String challengeId);

  LoginChallengeResponse emailMasked(String emailMasked);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginChallengeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginChallengeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginChallengeResponse call({
    bool requiresTwoFactor,
    String challengeId,
    String emailMasked,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoginChallengeResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoginChallengeResponse.copyWith.fieldName(...)`
class _$LoginChallengeResponseCWProxyImpl
    implements _$LoginChallengeResponseCWProxy {
  const _$LoginChallengeResponseCWProxyImpl(this._value);

  final LoginChallengeResponse _value;

  @override
  LoginChallengeResponse requiresTwoFactor(bool requiresTwoFactor) =>
      this(requiresTwoFactor: requiresTwoFactor);

  @override
  LoginChallengeResponse challengeId(String challengeId) =>
      this(challengeId: challengeId);

  @override
  LoginChallengeResponse emailMasked(String emailMasked) =>
      this(emailMasked: emailMasked);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginChallengeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginChallengeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginChallengeResponse call({
    Object? requiresTwoFactor = const $CopyWithPlaceholder(),
    Object? challengeId = const $CopyWithPlaceholder(),
    Object? emailMasked = const $CopyWithPlaceholder(),
  }) {
    return LoginChallengeResponse(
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

extension $LoginChallengeResponseCopyWith on LoginChallengeResponse {
  /// Returns a callable class that can be used as follows: `instanceOfLoginChallengeResponse.copyWith(...)` or like so:`instanceOfLoginChallengeResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoginChallengeResponseCWProxy get copyWith =>
      _$LoginChallengeResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginChallengeResponse _$LoginChallengeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LoginChallengeResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['requiresTwoFactor', 'challengeId', 'emailMasked'],
  );
  final val = LoginChallengeResponse(
    requiresTwoFactor: $checkedConvert('requiresTwoFactor', (v) => v as bool),
    challengeId: $checkedConvert('challengeId', (v) => v as String),
    emailMasked: $checkedConvert('emailMasked', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$LoginChallengeResponseToJson(
  LoginChallengeResponse instance,
) => <String, dynamic>{
  'requiresTwoFactor': instance.requiresTwoFactor,
  'challengeId': instance.challengeId,
  'emailMasked': instance.emailMasked,
};
