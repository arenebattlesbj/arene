// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_verdict_item_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TodayVerdictItemResponseCWProxy {
  TodayVerdictItemResponse id(String? id);

  TodayVerdictItemResponse sourceType(
    TodayVerdictItemResponseSourceTypeEnum sourceType,
  );

  TodayVerdictItemResponse sourceId(String sourceId);

  TodayVerdictItemResponse status(TodayVerdictItemResponseStatusEnum status);

  TodayVerdictItemResponse revealAt(String revealAt);

  TodayVerdictItemResponse duel(DuelVerdictDetailsResponse duel);

  TodayVerdictItemResponse sealed_(SealedPayloadResponse? sealed_);

  TodayVerdictItemResponse revealedAt(String? revealedAt);

  TodayVerdictItemResponse key(String? key);

  TodayVerdictItemResponse result(RevealedVerdictResponseResult? result);

  TodayVerdictItemResponse myVoteCandidateId(String? myVoteCandidateId);

  TodayVerdictItemResponse isDecisiveVoter(bool isDecisiveVoter);

  TodayVerdictItemResponse predictionCorrect(bool? predictionCorrect);

  TodayVerdictItemResponse flairEarned(num? flairEarned);

  TodayVerdictItemResponse badgesEarned(
    List<EarnedVerdictBadgeResponse>? badgesEarned,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayVerdictItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayVerdictItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayVerdictItemResponse call({
    String? id,
    TodayVerdictItemResponseSourceTypeEnum sourceType,
    String sourceId,
    TodayVerdictItemResponseStatusEnum status,
    String revealAt,
    DuelVerdictDetailsResponse duel,
    SealedPayloadResponse? sealed_,
    String? revealedAt,
    String? key,
    RevealedVerdictResponseResult? result,
    String? myVoteCandidateId,
    bool isDecisiveVoter,
    bool? predictionCorrect,
    num? flairEarned,
    List<EarnedVerdictBadgeResponse>? badgesEarned,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTodayVerdictItemResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTodayVerdictItemResponse.copyWith.fieldName(...)`
class _$TodayVerdictItemResponseCWProxyImpl
    implements _$TodayVerdictItemResponseCWProxy {
  const _$TodayVerdictItemResponseCWProxyImpl(this._value);

  final TodayVerdictItemResponse _value;

  @override
  TodayVerdictItemResponse id(String? id) => this(id: id);

  @override
  TodayVerdictItemResponse sourceType(
    TodayVerdictItemResponseSourceTypeEnum sourceType,
  ) => this(sourceType: sourceType);

  @override
  TodayVerdictItemResponse sourceId(String sourceId) =>
      this(sourceId: sourceId);

  @override
  TodayVerdictItemResponse status(TodayVerdictItemResponseStatusEnum status) =>
      this(status: status);

  @override
  TodayVerdictItemResponse revealAt(String revealAt) =>
      this(revealAt: revealAt);

  @override
  TodayVerdictItemResponse duel(DuelVerdictDetailsResponse duel) =>
      this(duel: duel);

  @override
  TodayVerdictItemResponse sealed_(SealedPayloadResponse? sealed_) =>
      this(sealed_: sealed_);

  @override
  TodayVerdictItemResponse revealedAt(String? revealedAt) =>
      this(revealedAt: revealedAt);

  @override
  TodayVerdictItemResponse key(String? key) => this(key: key);

  @override
  TodayVerdictItemResponse result(RevealedVerdictResponseResult? result) =>
      this(result: result);

  @override
  TodayVerdictItemResponse myVoteCandidateId(String? myVoteCandidateId) =>
      this(myVoteCandidateId: myVoteCandidateId);

  @override
  TodayVerdictItemResponse isDecisiveVoter(bool isDecisiveVoter) =>
      this(isDecisiveVoter: isDecisiveVoter);

  @override
  TodayVerdictItemResponse predictionCorrect(bool? predictionCorrect) =>
      this(predictionCorrect: predictionCorrect);

  @override
  TodayVerdictItemResponse flairEarned(num? flairEarned) =>
      this(flairEarned: flairEarned);

  @override
  TodayVerdictItemResponse badgesEarned(
    List<EarnedVerdictBadgeResponse>? badgesEarned,
  ) => this(badgesEarned: badgesEarned);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayVerdictItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayVerdictItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayVerdictItemResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? sourceType = const $CopyWithPlaceholder(),
    Object? sourceId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? revealAt = const $CopyWithPlaceholder(),
    Object? duel = const $CopyWithPlaceholder(),
    Object? sealed_ = const $CopyWithPlaceholder(),
    Object? revealedAt = const $CopyWithPlaceholder(),
    Object? key = const $CopyWithPlaceholder(),
    Object? result = const $CopyWithPlaceholder(),
    Object? myVoteCandidateId = const $CopyWithPlaceholder(),
    Object? isDecisiveVoter = const $CopyWithPlaceholder(),
    Object? predictionCorrect = const $CopyWithPlaceholder(),
    Object? flairEarned = const $CopyWithPlaceholder(),
    Object? badgesEarned = const $CopyWithPlaceholder(),
  }) {
    return TodayVerdictItemResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String?,
      sourceType: sourceType == const $CopyWithPlaceholder()
          ? _value.sourceType
          // ignore: cast_nullable_to_non_nullable
          : sourceType as TodayVerdictItemResponseSourceTypeEnum,
      sourceId: sourceId == const $CopyWithPlaceholder()
          ? _value.sourceId
          // ignore: cast_nullable_to_non_nullable
          : sourceId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as TodayVerdictItemResponseStatusEnum,
      revealAt: revealAt == const $CopyWithPlaceholder()
          ? _value.revealAt
          // ignore: cast_nullable_to_non_nullable
          : revealAt as String,
      duel: duel == const $CopyWithPlaceholder()
          ? _value.duel
          // ignore: cast_nullable_to_non_nullable
          : duel as DuelVerdictDetailsResponse,
      sealed_: sealed_ == const $CopyWithPlaceholder()
          ? _value.sealed_
          // ignore: cast_nullable_to_non_nullable
          : sealed_ as SealedPayloadResponse?,
      revealedAt: revealedAt == const $CopyWithPlaceholder()
          ? _value.revealedAt
          // ignore: cast_nullable_to_non_nullable
          : revealedAt as String?,
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String?,
      result: result == const $CopyWithPlaceholder()
          ? _value.result
          // ignore: cast_nullable_to_non_nullable
          : result as RevealedVerdictResponseResult?,
      myVoteCandidateId: myVoteCandidateId == const $CopyWithPlaceholder()
          ? _value.myVoteCandidateId
          // ignore: cast_nullable_to_non_nullable
          : myVoteCandidateId as String?,
      isDecisiveVoter: isDecisiveVoter == const $CopyWithPlaceholder()
          ? _value.isDecisiveVoter
          // ignore: cast_nullable_to_non_nullable
          : isDecisiveVoter as bool,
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

extension $TodayVerdictItemResponseCopyWith on TodayVerdictItemResponse {
  /// Returns a callable class that can be used as follows: `instanceOfTodayVerdictItemResponse.copyWith(...)` or like so:`instanceOfTodayVerdictItemResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TodayVerdictItemResponseCWProxy get copyWith =>
      _$TodayVerdictItemResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodayVerdictItemResponse _$TodayVerdictItemResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TodayVerdictItemResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'sourceType',
      'sourceId',
      'status',
      'revealAt',
      'duel',
      'myVoteCandidateId',
      'isDecisiveVoter',
    ],
  );
  final val = TodayVerdictItemResponse(
    id: $checkedConvert('id', (v) => v as String?),
    sourceType: $checkedConvert(
      'sourceType',
      (v) => $enumDecode(_$TodayVerdictItemResponseSourceTypeEnumEnumMap, v),
    ),
    sourceId: $checkedConvert('sourceId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$TodayVerdictItemResponseStatusEnumEnumMap, v),
    ),
    revealAt: $checkedConvert('revealAt', (v) => v as String),
    duel: $checkedConvert(
      'duel',
      (v) => DuelVerdictDetailsResponse.fromJson(v as Map<String, dynamic>),
    ),
    sealed_: $checkedConvert(
      'sealed',
      (v) => v == null
          ? null
          : SealedPayloadResponse.fromJson(v as Map<String, dynamic>),
    ),
    revealedAt: $checkedConvert('revealedAt', (v) => v as String?),
    key: $checkedConvert('key', (v) => v as String?),
    result: $checkedConvert(
      'result',
      (v) => v == null
          ? null
          : RevealedVerdictResponseResult.fromJson(v as Map<String, dynamic>),
    ),
    myVoteCandidateId: $checkedConvert(
      'myVoteCandidateId',
      (v) => v as String?,
    ),
    isDecisiveVoter: $checkedConvert('isDecisiveVoter', (v) => v as bool),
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
}, fieldKeyMap: const {'sealed_': 'sealed'});

Map<String, dynamic> _$TodayVerdictItemResponseToJson(
  TodayVerdictItemResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'sourceType':
      _$TodayVerdictItemResponseSourceTypeEnumEnumMap[instance.sourceType]!,
  'sourceId': instance.sourceId,
  'status': _$TodayVerdictItemResponseStatusEnumEnumMap[instance.status]!,
  'revealAt': instance.revealAt,
  'duel': instance.duel.toJson(),
  'sealed': ?instance.sealed_?.toJson(),
  'revealedAt': ?instance.revealedAt,
  'key': ?instance.key,
  'result': ?instance.result?.toJson(),
  'myVoteCandidateId': instance.myVoteCandidateId,
  'isDecisiveVoter': instance.isDecisiveVoter,
  'predictionCorrect': ?instance.predictionCorrect,
  'flairEarned': ?instance.flairEarned,
  'badgesEarned': ?instance.badgesEarned?.map((e) => e.toJson()).toList(),
};

const _$TodayVerdictItemResponseSourceTypeEnumEnumMap = {
  TodayVerdictItemResponseSourceTypeEnum.duel: 'duel',
};

const _$TodayVerdictItemResponseStatusEnumEnumMap = {
  TodayVerdictItemResponseStatusEnum.pending: 'pending',
  TodayVerdictItemResponseStatusEnum.sealed_: 'sealed',
  TodayVerdictItemResponseStatusEnum.revealed: 'revealed',
};
