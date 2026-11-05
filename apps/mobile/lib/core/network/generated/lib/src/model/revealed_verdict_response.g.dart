// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revealed_verdict_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RevealedVerdictResponseCWProxy {
  RevealedVerdictResponse id(String id);

  RevealedVerdictResponse sourceType(
    RevealedVerdictResponseSourceTypeEnum sourceType,
  );

  RevealedVerdictResponse sourceId(String sourceId);

  RevealedVerdictResponse status(RevealedVerdictResponseStatusEnum status);

  RevealedVerdictResponse revealAt(String revealAt);

  RevealedVerdictResponse revealedAt(String revealedAt);

  RevealedVerdictResponse key(String key);

  RevealedVerdictResponse result(RevealedVerdictResponseResult result);

  RevealedVerdictResponse duel(DuelVerdictDetailsResponse? duel);

  RevealedVerdictResponse myVoteCandidateId(String? myVoteCandidateId);

  RevealedVerdictResponse isDecisiveVoter(bool? isDecisiveVoter);

  RevealedVerdictResponse predictionCorrect(bool? predictionCorrect);

  RevealedVerdictResponse flairEarned(num? flairEarned);

  RevealedVerdictResponse badgesEarned(
    List<EarnedVerdictBadgeResponse>? badgesEarned,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RevealedVerdictResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RevealedVerdictResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RevealedVerdictResponse call({
    String id,
    RevealedVerdictResponseSourceTypeEnum sourceType,
    String sourceId,
    RevealedVerdictResponseStatusEnum status,
    String revealAt,
    String revealedAt,
    String key,
    RevealedVerdictResponseResult result,
    DuelVerdictDetailsResponse? duel,
    String? myVoteCandidateId,
    bool? isDecisiveVoter,
    bool? predictionCorrect,
    num? flairEarned,
    List<EarnedVerdictBadgeResponse>? badgesEarned,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRevealedVerdictResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRevealedVerdictResponse.copyWith.fieldName(...)`
class _$RevealedVerdictResponseCWProxyImpl
    implements _$RevealedVerdictResponseCWProxy {
  const _$RevealedVerdictResponseCWProxyImpl(this._value);

  final RevealedVerdictResponse _value;

  @override
  RevealedVerdictResponse id(String id) => this(id: id);

  @override
  RevealedVerdictResponse sourceType(
    RevealedVerdictResponseSourceTypeEnum sourceType,
  ) => this(sourceType: sourceType);

  @override
  RevealedVerdictResponse sourceId(String sourceId) => this(sourceId: sourceId);

  @override
  RevealedVerdictResponse status(RevealedVerdictResponseStatusEnum status) =>
      this(status: status);

  @override
  RevealedVerdictResponse revealAt(String revealAt) => this(revealAt: revealAt);

  @override
  RevealedVerdictResponse revealedAt(String revealedAt) =>
      this(revealedAt: revealedAt);

  @override
  RevealedVerdictResponse key(String key) => this(key: key);

  @override
  RevealedVerdictResponse result(RevealedVerdictResponseResult result) =>
      this(result: result);

  @override
  RevealedVerdictResponse duel(DuelVerdictDetailsResponse? duel) =>
      this(duel: duel);

  @override
  RevealedVerdictResponse myVoteCandidateId(String? myVoteCandidateId) =>
      this(myVoteCandidateId: myVoteCandidateId);

  @override
  RevealedVerdictResponse isDecisiveVoter(bool? isDecisiveVoter) =>
      this(isDecisiveVoter: isDecisiveVoter);

  @override
  RevealedVerdictResponse predictionCorrect(bool? predictionCorrect) =>
      this(predictionCorrect: predictionCorrect);

  @override
  RevealedVerdictResponse flairEarned(num? flairEarned) =>
      this(flairEarned: flairEarned);

  @override
  RevealedVerdictResponse badgesEarned(
    List<EarnedVerdictBadgeResponse>? badgesEarned,
  ) => this(badgesEarned: badgesEarned);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RevealedVerdictResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RevealedVerdictResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RevealedVerdictResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? sourceType = const $CopyWithPlaceholder(),
    Object? sourceId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? revealAt = const $CopyWithPlaceholder(),
    Object? revealedAt = const $CopyWithPlaceholder(),
    Object? key = const $CopyWithPlaceholder(),
    Object? result = const $CopyWithPlaceholder(),
    Object? duel = const $CopyWithPlaceholder(),
    Object? myVoteCandidateId = const $CopyWithPlaceholder(),
    Object? isDecisiveVoter = const $CopyWithPlaceholder(),
    Object? predictionCorrect = const $CopyWithPlaceholder(),
    Object? flairEarned = const $CopyWithPlaceholder(),
    Object? badgesEarned = const $CopyWithPlaceholder(),
  }) {
    return RevealedVerdictResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      sourceType: sourceType == const $CopyWithPlaceholder()
          ? _value.sourceType
          // ignore: cast_nullable_to_non_nullable
          : sourceType as RevealedVerdictResponseSourceTypeEnum,
      sourceId: sourceId == const $CopyWithPlaceholder()
          ? _value.sourceId
          // ignore: cast_nullable_to_non_nullable
          : sourceId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as RevealedVerdictResponseStatusEnum,
      revealAt: revealAt == const $CopyWithPlaceholder()
          ? _value.revealAt
          // ignore: cast_nullable_to_non_nullable
          : revealAt as String,
      revealedAt: revealedAt == const $CopyWithPlaceholder()
          ? _value.revealedAt
          // ignore: cast_nullable_to_non_nullable
          : revealedAt as String,
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      result: result == const $CopyWithPlaceholder()
          ? _value.result
          // ignore: cast_nullable_to_non_nullable
          : result as RevealedVerdictResponseResult,
      duel: duel == const $CopyWithPlaceholder()
          ? _value.duel
          // ignore: cast_nullable_to_non_nullable
          : duel as DuelVerdictDetailsResponse?,
      myVoteCandidateId: myVoteCandidateId == const $CopyWithPlaceholder()
          ? _value.myVoteCandidateId
          // ignore: cast_nullable_to_non_nullable
          : myVoteCandidateId as String?,
      isDecisiveVoter: isDecisiveVoter == const $CopyWithPlaceholder()
          ? _value.isDecisiveVoter
          // ignore: cast_nullable_to_non_nullable
          : isDecisiveVoter as bool?,
      predictionCorrect: predictionCorrect == const $CopyWithPlaceholder()
          ? _value.predictionCorrect
          // ignore: cast_nullable_to_non_nullable
          : predictionCorrect as bool?,
      flairEarned: flairEarned == const $CopyWithPlaceholder()
          ? _value.flairEarned
          // ignore: cast_nullable_to_non_nullable
          : flairEarned as num?,
      badgesEarned: badgesEarned == const $CopyWithPlaceholder()
          ? _value.badgesEarned
          // ignore: cast_nullable_to_non_nullable
          : badgesEarned as List<EarnedVerdictBadgeResponse>?,
    );
  }
}

extension $RevealedVerdictResponseCopyWith on RevealedVerdictResponse {
  /// Returns a callable class that can be used as follows: `instanceOfRevealedVerdictResponse.copyWith(...)` or like so:`instanceOfRevealedVerdictResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RevealedVerdictResponseCWProxy get copyWith =>
      _$RevealedVerdictResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RevealedVerdictResponse _$RevealedVerdictResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RevealedVerdictResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'sourceType',
      'sourceId',
      'status',
      'revealAt',
      'revealedAt',
      'key',
      'result',
    ],
  );
  final val = RevealedVerdictResponse(
    id: $checkedConvert('id', (v) => v as String),
    sourceType: $checkedConvert(
      'sourceType',
      (v) => $enumDecode(_$RevealedVerdictResponseSourceTypeEnumEnumMap, v),
    ),
    sourceId: $checkedConvert('sourceId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$RevealedVerdictResponseStatusEnumEnumMap, v),
    ),
    revealAt: $checkedConvert('revealAt', (v) => v as String),
    revealedAt: $checkedConvert('revealedAt', (v) => v as String),
    key: $checkedConvert('key', (v) => v as String),
    result: $checkedConvert(
      'result',
      (v) => RevealedVerdictResponseResult.fromJson(v as Map<String, dynamic>),
    ),
    duel: $checkedConvert(
      'duel',
      (v) => v == null
          ? null
          : DuelVerdictDetailsResponse.fromJson(v as Map<String, dynamic>),
    ),
    myVoteCandidateId: $checkedConvert(
      'myVoteCandidateId',
      (v) => v as String?,
    ),
    isDecisiveVoter: $checkedConvert('isDecisiveVoter', (v) => v as bool?),
    predictionCorrect: $checkedConvert('predictionCorrect', (v) => v as bool?),
    flairEarned: $checkedConvert('flairEarned', (v) => v as num?),
    badgesEarned: $checkedConvert(
      'badgesEarned',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) =>
                EarnedVerdictBadgeResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$RevealedVerdictResponseToJson(
  RevealedVerdictResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'sourceType':
      _$RevealedVerdictResponseSourceTypeEnumEnumMap[instance.sourceType]!,
  'sourceId': instance.sourceId,
  'status': _$RevealedVerdictResponseStatusEnumEnumMap[instance.status]!,
  'revealAt': instance.revealAt,
  'revealedAt': instance.revealedAt,
  'key': instance.key,
  'result': instance.result.toJson(),
  'duel': ?instance.duel?.toJson(),
  'myVoteCandidateId': ?instance.myVoteCandidateId,
  'isDecisiveVoter': ?instance.isDecisiveVoter,
  'predictionCorrect': ?instance.predictionCorrect,
  'flairEarned': ?instance.flairEarned,
  'badgesEarned': ?instance.badgesEarned?.map((e) => e.toJson()).toList(),
};

const _$RevealedVerdictResponseSourceTypeEnumEnumMap = {
  RevealedVerdictResponseSourceTypeEnum.duel: 'duel',
  RevealedVerdictResponseSourceTypeEnum.battle: 'battle',
};

const _$RevealedVerdictResponseStatusEnumEnumMap = {
  RevealedVerdictResponseStatusEnum.revealed: 'revealed',
};
