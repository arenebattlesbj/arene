// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_creator_challenge_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ScheduleCreatorChallengeDtoCWProxy {
  ScheduleCreatorChallengeDto opensAt(DateTime opensAt);

  ScheduleCreatorChallengeDto votingClosesAt(DateTime votingClosesAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ScheduleCreatorChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ScheduleCreatorChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ScheduleCreatorChallengeDto call({DateTime opensAt, DateTime votingClosesAt});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfScheduleCreatorChallengeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfScheduleCreatorChallengeDto.copyWith.fieldName(...)`
class _$ScheduleCreatorChallengeDtoCWProxyImpl
    implements _$ScheduleCreatorChallengeDtoCWProxy {
  const _$ScheduleCreatorChallengeDtoCWProxyImpl(this._value);

  final ScheduleCreatorChallengeDto _value;

  @override
  ScheduleCreatorChallengeDto opensAt(DateTime opensAt) =>
      this(opensAt: opensAt);

  @override
  ScheduleCreatorChallengeDto votingClosesAt(DateTime votingClosesAt) =>
      this(votingClosesAt: votingClosesAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ScheduleCreatorChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ScheduleCreatorChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ScheduleCreatorChallengeDto call({
    Object? opensAt = const $CopyWithPlaceholder(),
    Object? votingClosesAt = const $CopyWithPlaceholder(),
  }) {
    return ScheduleCreatorChallengeDto(
      opensAt: opensAt == const $CopyWithPlaceholder()
          ? _value.opensAt
          // ignore: cast_nullable_to_non_nullable
          : opensAt as DateTime,
      votingClosesAt: votingClosesAt == const $CopyWithPlaceholder()
          ? _value.votingClosesAt
          // ignore: cast_nullable_to_non_nullable
          : votingClosesAt as DateTime,
    );
  }
}

extension $ScheduleCreatorChallengeDtoCopyWith on ScheduleCreatorChallengeDto {
  /// Returns a callable class that can be used as follows: `instanceOfScheduleCreatorChallengeDto.copyWith(...)` or like so:`instanceOfScheduleCreatorChallengeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ScheduleCreatorChallengeDtoCWProxy get copyWith =>
      _$ScheduleCreatorChallengeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScheduleCreatorChallengeDto _$ScheduleCreatorChallengeDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ScheduleCreatorChallengeDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['opensAt', 'votingClosesAt']);
  final val = ScheduleCreatorChallengeDto(
    opensAt: $checkedConvert('opensAt', (v) => DateTime.parse(v as String)),
    votingClosesAt: $checkedConvert(
      'votingClosesAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$ScheduleCreatorChallengeDtoToJson(
  ScheduleCreatorChallengeDto instance,
) => <String, dynamic>{
  'opensAt': instance.opensAt.toIso8601String(),
  'votingClosesAt': instance.votingClosesAt.toIso8601String(),
};
