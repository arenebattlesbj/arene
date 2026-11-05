// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duel_result_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DuelResultResponseCWProxy {
  DuelResultResponse sourceType(DuelResultResponseSourceTypeEnum sourceType);

  DuelResultResponse sourceId(String sourceId);

  DuelResultResponse decidedAt(String decidedAt);

  DuelResultResponse candidateAId(String candidateAId);

  DuelResultResponse candidateBId(String candidateBId);

  DuelResultResponse winnerId(String? winnerId);

  DuelResultResponse votesA(num votesA);

  DuelResultResponse votesB(num votesB);

  DuelResultResponse voteMargin(num voteMargin);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelResultResponse call({
    DuelResultResponseSourceTypeEnum sourceType,
    String sourceId,
    String decidedAt,
    String candidateAId,
    String candidateBId,
    String? winnerId,
    num votesA,
    num votesB,
    num voteMargin,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDuelResultResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDuelResultResponse.copyWith.fieldName(...)`
class _$DuelResultResponseCWProxyImpl implements _$DuelResultResponseCWProxy {
  const _$DuelResultResponseCWProxyImpl(this._value);

  final DuelResultResponse _value;

  @override
  DuelResultResponse sourceType(DuelResultResponseSourceTypeEnum sourceType) =>
      this(sourceType: sourceType);

  @override
  DuelResultResponse sourceId(String sourceId) => this(sourceId: sourceId);

  @override
  DuelResultResponse decidedAt(String decidedAt) => this(decidedAt: decidedAt);

  @override
  DuelResultResponse candidateAId(String candidateAId) =>
      this(candidateAId: candidateAId);

  @override
  DuelResultResponse candidateBId(String candidateBId) =>
      this(candidateBId: candidateBId);

  @override
  DuelResultResponse winnerId(String? winnerId) => this(winnerId: winnerId);

  @override
  DuelResultResponse votesA(num votesA) => this(votesA: votesA);

  @override
  DuelResultResponse votesB(num votesB) => this(votesB: votesB);

  @override
  DuelResultResponse voteMargin(num voteMargin) => this(voteMargin: voteMargin);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelResultResponse call({
    Object? sourceType = const $CopyWithPlaceholder(),
    Object? sourceId = const $CopyWithPlaceholder(),
    Object? decidedAt = const $CopyWithPlaceholder(),
    Object? candidateAId = const $CopyWithPlaceholder(),
    Object? candidateBId = const $CopyWithPlaceholder(),
    Object? winnerId = const $CopyWithPlaceholder(),
    Object? votesA = const $CopyWithPlaceholder(),
    Object? votesB = const $CopyWithPlaceholder(),
    Object? voteMargin = const $CopyWithPlaceholder(),
  }) {
    return DuelResultResponse(
      sourceType: sourceType == const $CopyWithPlaceholder()
          ? _value.sourceType
          // ignore: cast_nullable_to_non_nullable
          : sourceType as DuelResultResponseSourceTypeEnum,
      sourceId: sourceId == const $CopyWithPlaceholder()
          ? _value.sourceId
          // ignore: cast_nullable_to_non_nullable
          : sourceId as String,
      decidedAt: decidedAt == const $CopyWithPlaceholder()
          ? _value.decidedAt
          // ignore: cast_nullable_to_non_nullable
          : decidedAt as String,
      candidateAId: candidateAId == const $CopyWithPlaceholder()
          ? _value.candidateAId
          // ignore: cast_nullable_to_non_nullable
          : candidateAId as String,
      candidateBId: candidateBId == const $CopyWithPlaceholder()
          ? _value.candidateBId
          // ignore: cast_nullable_to_non_nullable
          : candidateBId as String,
      winnerId: winnerId == const $CopyWithPlaceholder()
          ? _value.winnerId
          // ignore: cast_nullable_to_non_nullable
          : winnerId as String?,
      votesA: votesA == const $CopyWithPlaceholder()
          ? _value.votesA
          // ignore: cast_nullable_to_non_nullable
          : votesA as num,
      votesB: votesB == const $CopyWithPlaceholder()
          ? _value.votesB
          // ignore: cast_nullable_to_non_nullable
          : votesB as num,
      voteMargin: voteMargin == const $CopyWithPlaceholder()
          ? _value.voteMargin
          // ignore: cast_nullable_to_non_nullable
          : voteMargin as num,
    );
  }
}

extension $DuelResultResponseCopyWith on DuelResultResponse {
  /// Returns a callable class that can be used as follows: `instanceOfDuelResultResponse.copyWith(...)` or like so:`instanceOfDuelResultResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DuelResultResponseCWProxy get copyWith =>
      _$DuelResultResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DuelResultResponse _$DuelResultResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DuelResultResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'sourceType',
          'sourceId',
          'decidedAt',
          'candidateAId',
          'candidateBId',
          'winnerId',
          'votesA',
          'votesB',
          'voteMargin',
        ],
      );
      final val = DuelResultResponse(
        sourceType: $checkedConvert(
          'sourceType',
          (v) => $enumDecode(_$DuelResultResponseSourceTypeEnumEnumMap, v),
        ),
        sourceId: $checkedConvert('sourceId', (v) => v as String),
        decidedAt: $checkedConvert('decidedAt', (v) => v as String),
        candidateAId: $checkedConvert('candidateAId', (v) => v as String),
        candidateBId: $checkedConvert('candidateBId', (v) => v as String),
        winnerId: $checkedConvert('winnerId', (v) => v as String?),
        votesA: $checkedConvert('votesA', (v) => v as num),
        votesB: $checkedConvert('votesB', (v) => v as num),
        voteMargin: $checkedConvert('voteMargin', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$DuelResultResponseToJson(
  DuelResultResponse instance,
) => <String, dynamic>{
  'sourceType': _$DuelResultResponseSourceTypeEnumEnumMap[instance.sourceType]!,
  'sourceId': instance.sourceId,
  'decidedAt': instance.decidedAt,
  'candidateAId': instance.candidateAId,
  'candidateBId': instance.candidateBId,
  'winnerId': instance.winnerId,
  'votesA': instance.votesA,
  'votesB': instance.votesB,
  'voteMargin': instance.voteMargin,
};

const _$DuelResultResponseSourceTypeEnumEnumMap = {
  DuelResultResponseSourceTypeEnum.duel: 'duel',
};
