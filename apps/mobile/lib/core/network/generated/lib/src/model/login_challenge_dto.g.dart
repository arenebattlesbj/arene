// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_challenge_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoginChallengeDtoCWProxy {
  LoginChallengeDto challengeId(String challengeId);

  LoginChallengeDto code(String code);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginChallengeDto call({String challengeId, String code});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoginChallengeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoginChallengeDto.copyWith.fieldName(...)`
class _$LoginChallengeDtoCWProxyImpl implements _$LoginChallengeDtoCWProxy {
  const _$LoginChallengeDtoCWProxyImpl(this._value);

  final LoginChallengeDto _value;

  @override
  LoginChallengeDto challengeId(String challengeId) =>
      this(challengeId: challengeId);

  @override
  LoginChallengeDto code(String code) => this(code: code);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoginChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoginChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  LoginChallengeDto call({
    Object? challengeId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return LoginChallengeDto(
      challengeId: challengeId == const $CopyWithPlaceholder()
          ? _value.challengeId
          // ignore: cast_nullable_to_non_nullable
          : challengeId as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $LoginChallengeDtoCopyWith on LoginChallengeDto {
  /// Returns a callable class that can be used as follows: `instanceOfLoginChallengeDto.copyWith(...)` or like so:`instanceOfLoginChallengeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoginChallengeDtoCWProxy get copyWith =>
      _$LoginChallengeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginChallengeDto _$LoginChallengeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoginChallengeDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['challengeId', 'code']);
      final val = LoginChallengeDto(
        challengeId: $checkedConvert('challengeId', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LoginChallengeDtoToJson(LoginChallengeDto instance) =>
    <String, dynamic>{
      'challengeId': instance.challengeId,
      'code': instance.code,
    };
