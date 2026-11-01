// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jury_invitation_result_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$JuryInvitationResultResponseCWProxy {
  JuryInvitationResultResponse status(
    JuryInvitationResultResponseStatusEnum status,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryInvitationResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryInvitationResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryInvitationResultResponse call({
    JuryInvitationResultResponseStatusEnum status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfJuryInvitationResultResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfJuryInvitationResultResponse.copyWith.fieldName(...)`
class _$JuryInvitationResultResponseCWProxyImpl
    implements _$JuryInvitationResultResponseCWProxy {
  const _$JuryInvitationResultResponseCWProxyImpl(this._value);

  final JuryInvitationResultResponse _value;

  @override
  JuryInvitationResultResponse status(
    JuryInvitationResultResponseStatusEnum status,
  ) => this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryInvitationResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryInvitationResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryInvitationResultResponse call({
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return JuryInvitationResultResponse(
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as JuryInvitationResultResponseStatusEnum,
    );
  }
}

extension $JuryInvitationResultResponseCopyWith
    on JuryInvitationResultResponse {
  /// Returns a callable class that can be used as follows: `instanceOfJuryInvitationResultResponse.copyWith(...)` or like so:`instanceOfJuryInvitationResultResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$JuryInvitationResultResponseCWProxy get copyWith =>
      _$JuryInvitationResultResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JuryInvitationResultResponse _$JuryInvitationResultResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('JuryInvitationResultResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['status']);
  final val = JuryInvitationResultResponse(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$JuryInvitationResultResponseStatusEnumEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$JuryInvitationResultResponseToJson(
  JuryInvitationResultResponse instance,
) => <String, dynamic>{
  'status': _$JuryInvitationResultResponseStatusEnumEnumMap[instance.status]!,
};

const _$JuryInvitationResultResponseStatusEnumEnumMap = {
  JuryInvitationResultResponseStatusEnum.accepted: 'accepted',
  JuryInvitationResultResponseStatusEnum.declined: 'declined',
};
