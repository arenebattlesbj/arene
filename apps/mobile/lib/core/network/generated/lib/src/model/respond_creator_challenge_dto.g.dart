// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'respond_creator_challenge_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RespondCreatorChallengeDtoCWProxy {
  RespondCreatorChallengeDto decision(
    RespondCreatorChallengeDtoDecisionEnum decision,
  );

  RespondCreatorChallengeDto mediaId(String? mediaId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RespondCreatorChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RespondCreatorChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RespondCreatorChallengeDto call({
    RespondCreatorChallengeDtoDecisionEnum decision,
    String? mediaId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRespondCreatorChallengeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRespondCreatorChallengeDto.copyWith.fieldName(...)`
class _$RespondCreatorChallengeDtoCWProxyImpl
    implements _$RespondCreatorChallengeDtoCWProxy {
  const _$RespondCreatorChallengeDtoCWProxyImpl(this._value);

  final RespondCreatorChallengeDto _value;

  @override
  RespondCreatorChallengeDto decision(
    RespondCreatorChallengeDtoDecisionEnum decision,
  ) => this(decision: decision);

  @override
  RespondCreatorChallengeDto mediaId(String? mediaId) => this(mediaId: mediaId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RespondCreatorChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RespondCreatorChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RespondCreatorChallengeDto call({
    Object? decision = const $CopyWithPlaceholder(),
    Object? mediaId = const $CopyWithPlaceholder(),
  }) {
    return RespondCreatorChallengeDto(
      decision: decision == const $CopyWithPlaceholder()
          ? _value.decision
          // ignore: cast_nullable_to_non_nullable
          : decision as RespondCreatorChallengeDtoDecisionEnum,
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String?,
    );
  }
}

extension $RespondCreatorChallengeDtoCopyWith on RespondCreatorChallengeDto {
  /// Returns a callable class that can be used as follows: `instanceOfRespondCreatorChallengeDto.copyWith(...)` or like so:`instanceOfRespondCreatorChallengeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RespondCreatorChallengeDtoCWProxy get copyWith =>
      _$RespondCreatorChallengeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RespondCreatorChallengeDto _$RespondCreatorChallengeDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RespondCreatorChallengeDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['decision']);
  final val = RespondCreatorChallengeDto(
    decision: $checkedConvert(
      'decision',
      (v) => $enumDecode(_$RespondCreatorChallengeDtoDecisionEnumEnumMap, v),
    ),
    mediaId: $checkedConvert('mediaId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$RespondCreatorChallengeDtoToJson(
  RespondCreatorChallengeDto instance,
) => <String, dynamic>{
  'decision':
      _$RespondCreatorChallengeDtoDecisionEnumEnumMap[instance.decision]!,
  'mediaId': ?instance.mediaId,
};

const _$RespondCreatorChallengeDtoDecisionEnumEnumMap = {
  RespondCreatorChallengeDtoDecisionEnum.accept: 'accept',
  RespondCreatorChallengeDtoDecisionEnum.reject: 'reject',
};
