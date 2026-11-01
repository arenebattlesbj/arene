// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jury_invitation_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$JuryInvitationResponseCWProxy {
  JuryInvitationResponse invitationId(String invitationId);

  JuryInvitationResponse battleId(String battleId);

  JuryInvitationResponse invitedAt(DateTime invitedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryInvitationResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryInvitationResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryInvitationResponse call({
    String invitationId,
    String battleId,
    DateTime invitedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfJuryInvitationResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfJuryInvitationResponse.copyWith.fieldName(...)`
class _$JuryInvitationResponseCWProxyImpl
    implements _$JuryInvitationResponseCWProxy {
  const _$JuryInvitationResponseCWProxyImpl(this._value);

  final JuryInvitationResponse _value;

  @override
  JuryInvitationResponse invitationId(String invitationId) =>
      this(invitationId: invitationId);

  @override
  JuryInvitationResponse battleId(String battleId) => this(battleId: battleId);

  @override
  JuryInvitationResponse invitedAt(DateTime invitedAt) =>
      this(invitedAt: invitedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryInvitationResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryInvitationResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryInvitationResponse call({
    Object? invitationId = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? invitedAt = const $CopyWithPlaceholder(),
  }) {
    return JuryInvitationResponse(
      invitationId: invitationId == const $CopyWithPlaceholder()
          ? _value.invitationId
          // ignore: cast_nullable_to_non_nullable
          : invitationId as String,
      battleId: battleId == const $CopyWithPlaceholder()
          ? _value.battleId
          // ignore: cast_nullable_to_non_nullable
          : battleId as String,
      invitedAt: invitedAt == const $CopyWithPlaceholder()
          ? _value.invitedAt
          // ignore: cast_nullable_to_non_nullable
          : invitedAt as DateTime,
    );
  }
}

extension $JuryInvitationResponseCopyWith on JuryInvitationResponse {
  /// Returns a callable class that can be used as follows: `instanceOfJuryInvitationResponse.copyWith(...)` or like so:`instanceOfJuryInvitationResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$JuryInvitationResponseCWProxy get copyWith =>
      _$JuryInvitationResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JuryInvitationResponse _$JuryInvitationResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('JuryInvitationResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['invitationId', 'battleId', 'invitedAt'],
  );
  final val = JuryInvitationResponse(
    invitationId: $checkedConvert('invitationId', (v) => v as String),
    battleId: $checkedConvert('battleId', (v) => v as String),
    invitedAt: $checkedConvert('invitedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$JuryInvitationResponseToJson(
  JuryInvitationResponse instance,
) => <String, dynamic>{
  'invitationId': instance.invitationId,
  'battleId': instance.battleId,
  'invitedAt': instance.invitedAt.toIso8601String(),
};
