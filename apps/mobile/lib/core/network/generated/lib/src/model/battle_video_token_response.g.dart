// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_video_token_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleVideoTokenResponseCWProxy {
  BattleVideoTokenResponse appId(String appId);

  BattleVideoTokenResponse channelName(String channelName);

  BattleVideoTokenResponse userAccount(String userAccount);

  BattleVideoTokenResponse token(String token);

  BattleVideoTokenResponse role(BattleVideoTokenResponseRoleEnum role);

  BattleVideoTokenResponse expiresAt(DateTime expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleVideoTokenResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleVideoTokenResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleVideoTokenResponse call({
    String appId,
    String channelName,
    String userAccount,
    String token,
    BattleVideoTokenResponseRoleEnum role,
    DateTime expiresAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleVideoTokenResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleVideoTokenResponse.copyWith.fieldName(...)`
class _$BattleVideoTokenResponseCWProxyImpl
    implements _$BattleVideoTokenResponseCWProxy {
  const _$BattleVideoTokenResponseCWProxyImpl(this._value);

  final BattleVideoTokenResponse _value;

  @override
  BattleVideoTokenResponse appId(String appId) => this(appId: appId);

  @override
  BattleVideoTokenResponse channelName(String channelName) =>
      this(channelName: channelName);

  @override
  BattleVideoTokenResponse userAccount(String userAccount) =>
      this(userAccount: userAccount);

  @override
  BattleVideoTokenResponse token(String token) => this(token: token);

  @override
  BattleVideoTokenResponse role(BattleVideoTokenResponseRoleEnum role) =>
      this(role: role);

  @override
  BattleVideoTokenResponse expiresAt(DateTime expiresAt) =>
      this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleVideoTokenResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleVideoTokenResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleVideoTokenResponse call({
    Object? appId = const $CopyWithPlaceholder(),
    Object? channelName = const $CopyWithPlaceholder(),
    Object? userAccount = const $CopyWithPlaceholder(),
    Object? token = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return BattleVideoTokenResponse(
      appId: appId == const $CopyWithPlaceholder()
          ? _value.appId
          // ignore: cast_nullable_to_non_nullable
          : appId as String,
      channelName: channelName == const $CopyWithPlaceholder()
          ? _value.channelName
          // ignore: cast_nullable_to_non_nullable
          : channelName as String,
      userAccount: userAccount == const $CopyWithPlaceholder()
          ? _value.userAccount
          // ignore: cast_nullable_to_non_nullable
          : userAccount as String,
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as BattleVideoTokenResponseRoleEnum,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
    );
  }
}

extension $BattleVideoTokenResponseCopyWith on BattleVideoTokenResponse {
  /// Returns a callable class that can be used as follows: `instanceOfBattleVideoTokenResponse.copyWith(...)` or like so:`instanceOfBattleVideoTokenResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleVideoTokenResponseCWProxy get copyWith =>
      _$BattleVideoTokenResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleVideoTokenResponse _$BattleVideoTokenResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BattleVideoTokenResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'appId',
      'channelName',
      'userAccount',
      'token',
      'role',
      'expiresAt',
    ],
  );
  final val = BattleVideoTokenResponse(
    appId: $checkedConvert('appId', (v) => v as String),
    channelName: $checkedConvert('channelName', (v) => v as String),
    userAccount: $checkedConvert('userAccount', (v) => v as String),
    token: $checkedConvert('token', (v) => v as String),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(_$BattleVideoTokenResponseRoleEnumEnumMap, v),
    ),
    expiresAt: $checkedConvert('expiresAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$BattleVideoTokenResponseToJson(
  BattleVideoTokenResponse instance,
) => <String, dynamic>{
  'appId': instance.appId,
  'channelName': instance.channelName,
  'userAccount': instance.userAccount,
  'token': instance.token,
  'role': _$BattleVideoTokenResponseRoleEnumEnumMap[instance.role]!,
  'expiresAt': instance.expiresAt.toIso8601String(),
};

const _$BattleVideoTokenResponseRoleEnumEnumMap = {
  BattleVideoTokenResponseRoleEnum.publisher: 'publisher',
  BattleVideoTokenResponseRoleEnum.subscriber: 'subscriber',
};
