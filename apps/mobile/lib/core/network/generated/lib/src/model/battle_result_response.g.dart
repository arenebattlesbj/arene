// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_result_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleResultResponseCWProxy {
  BattleResultResponse sourceType(
    BattleResultResponseSourceTypeEnum sourceType,
  );

  BattleResultResponse sourceId(String sourceId);

  BattleResultResponse decidedAt(String decidedAt);

  BattleResultResponse winnerId(String winnerId);

  BattleResultResponse winnerSide(
    BattleResultResponseWinnerSideEnum winnerSide,
  );

  BattleResultResponse pointsA(num pointsA);

  BattleResultResponse pointsB(num pointsB);

  BattleResultResponse votesA(num votesA);

  BattleResultResponse votesB(num votesB);

  BattleResultResponse specialEvent(bool specialEvent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleResultResponse call({
    BattleResultResponseSourceTypeEnum sourceType,
    String sourceId,
    String decidedAt,
    String winnerId,
    BattleResultResponseWinnerSideEnum winnerSide,
    num pointsA,
    num pointsB,
    num votesA,
    num votesB,
    bool specialEvent,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleResultResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleResultResponse.copyWith.fieldName(...)`
class _$BattleResultResponseCWProxyImpl
    implements _$BattleResultResponseCWProxy {
  const _$BattleResultResponseCWProxyImpl(this._value);

  final BattleResultResponse _value;

  @override
  BattleResultResponse sourceType(
    BattleResultResponseSourceTypeEnum sourceType,
  ) => this(sourceType: sourceType);

  @override
  BattleResultResponse sourceId(String sourceId) => this(sourceId: sourceId);

  @override
  BattleResultResponse decidedAt(String decidedAt) =>
      this(decidedAt: decidedAt);

  @override
  BattleResultResponse winnerId(String winnerId) => this(winnerId: winnerId);

  @override
  BattleResultResponse winnerSide(
    BattleResultResponseWinnerSideEnum winnerSide,
  ) => this(winnerSide: winnerSide);

  @override
  BattleResultResponse pointsA(num pointsA) => this(pointsA: pointsA);

  @override
  BattleResultResponse pointsB(num pointsB) => this(pointsB: pointsB);

  @override
  BattleResultResponse votesA(num votesA) => this(votesA: votesA);

  @override
  BattleResultResponse votesB(num votesB) => this(votesB: votesB);

  @override
  BattleResultResponse specialEvent(bool specialEvent) =>
      this(specialEvent: specialEvent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleResultResponse call({
    Object? sourceType = const $CopyWithPlaceholder(),
    Object? sourceId = const $CopyWithPlaceholder(),
    Object? decidedAt = const $CopyWithPlaceholder(),
    Object? winnerId = const $CopyWithPlaceholder(),
    Object? winnerSide = const $CopyWithPlaceholder(),
    Object? pointsA = const $CopyWithPlaceholder(),
    Object? pointsB = const $CopyWithPlaceholder(),
    Object? votesA = const $CopyWithPlaceholder(),
    Object? votesB = const $CopyWithPlaceholder(),
    Object? specialEvent = const $CopyWithPlaceholder(),
  }) {
    return BattleResultResponse(
      sourceType: sourceType == const $CopyWithPlaceholder()
          ? _value.sourceType
          // ignore: cast_nullable_to_non_nullable
          : sourceType as BattleResultResponseSourceTypeEnum,
      sourceId: sourceId == const $CopyWithPlaceholder()
          ? _value.sourceId
          // ignore: cast_nullable_to_non_nullable
          : sourceId as String,
      decidedAt: decidedAt == const $CopyWithPlaceholder()
          ? _value.decidedAt
          // ignore: cast_nullable_to_non_nullable
          : decidedAt as String,
      winnerId: winnerId == const $CopyWithPlaceholder()
          ? _value.winnerId
          // ignore: cast_nullable_to_non_nullable
          : winnerId as String,
      winnerSide: winnerSide == const $CopyWithPlaceholder()
          ? _value.winnerSide
          // ignore: cast_nullable_to_non_nullable
          : winnerSide as BattleResultResponseWinnerSideEnum,
      pointsA: pointsA == const $CopyWithPlaceholder()
          ? _value.pointsA
          // ignore: cast_nullable_to_non_nullable
          : pointsA as num,
      pointsB: pointsB == const $CopyWithPlaceholder()
          ? _value.pointsB
          // ignore: cast_nullable_to_non_nullable
          : pointsB as num,
      votesA: votesA == const $CopyWithPlaceholder()
          ? _value.votesA
          // ignore: cast_nullable_to_non_nullable
          : votesA as num,
      votesB: votesB == const $CopyWithPlaceholder()
          ? _value.votesB
          // ignore: cast_nullable_to_non_nullable
          : votesB as num,
      specialEvent: specialEvent == const $CopyWithPlaceholder()
          ? _value.specialEvent
          // ignore: cast_nullable_to_non_nullable
          : specialEvent as bool,
    );
  }
}

extension $BattleResultResponseCopyWith on BattleResultResponse {
  /// Returns a callable class that can be used as follows: `instanceOfBattleResultResponse.copyWith(...)` or like so:`instanceOfBattleResultResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleResultResponseCWProxy get copyWith =>
      _$BattleResultResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleResultResponse _$BattleResultResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BattleResultResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'sourceType',
      'sourceId',
      'decidedAt',
      'winnerId',
      'winnerSide',
      'pointsA',
      'pointsB',
      'votesA',
      'votesB',
      'specialEvent',
    ],
  );
  final val = BattleResultResponse(
    sourceType: $checkedConvert(
      'sourceType',
      (v) => $enumDecode(_$BattleResultResponseSourceTypeEnumEnumMap, v),
    ),
    sourceId: $checkedConvert('sourceId', (v) => v as String),
    decidedAt: $checkedConvert('decidedAt', (v) => v as String),
    winnerId: $checkedConvert('winnerId', (v) => v as String),
    winnerSide: $checkedConvert(
      'winnerSide',
      (v) => $enumDecode(_$BattleResultResponseWinnerSideEnumEnumMap, v),
    ),
    pointsA: $checkedConvert('pointsA', (v) => v as num),
    pointsB: $checkedConvert('pointsB', (v) => v as num),
    votesA: $checkedConvert('votesA', (v) => v as num),
    votesB: $checkedConvert('votesB', (v) => v as num),
    specialEvent: $checkedConvert('specialEvent', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BattleResultResponseToJson(
  BattleResultResponse instance,
) => <String, dynamic>{
  'sourceType':
      _$BattleResultResponseSourceTypeEnumEnumMap[instance.sourceType]!,
  'sourceId': instance.sourceId,
  'decidedAt': instance.decidedAt,
  'winnerId': instance.winnerId,
  'winnerSide':
      _$BattleResultResponseWinnerSideEnumEnumMap[instance.winnerSide]!,
  'pointsA': instance.pointsA,
  'pointsB': instance.pointsB,
  'votesA': instance.votesA,
  'votesB': instance.votesB,
  'specialEvent': instance.specialEvent,
};

const _$BattleResultResponseSourceTypeEnumEnumMap = {
  BattleResultResponseSourceTypeEnum.battle: 'battle',
};

const _$BattleResultResponseWinnerSideEnumEnumMap = {
  BattleResultResponseWinnerSideEnum.A: 'A',
  BattleResultResponseWinnerSideEnum.B: 'B',
};
