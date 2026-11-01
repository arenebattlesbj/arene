// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battleended.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BATTLEENDEDCWProxy {
  BATTLEENDED type(BATTLEENDEDTypeEnum type);

  BATTLEENDED battleId(String battleId);

  BATTLEENDED seq(int seq);

  BATTLEENDED at(DateTime at);

  BATTLEENDED winner(BATTLEENDEDWinnerEnum winner);

  BATTLEENDED pointsA(int pointsA);

  BATTLEENDED pointsB(int pointsB);

  BATTLEENDED decidedByTiebreak(bool decidedByTiebreak);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BATTLEENDED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BATTLEENDED(...).copyWith(id: 12, name: "My name")
  /// ````
  BATTLEENDED call({
    BATTLEENDEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    BATTLEENDEDWinnerEnum winner,
    int pointsA,
    int pointsB,
    bool decidedByTiebreak,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBATTLEENDED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBATTLEENDED.copyWith.fieldName(...)`
class _$BATTLEENDEDCWProxyImpl implements _$BATTLEENDEDCWProxy {
  const _$BATTLEENDEDCWProxyImpl(this._value);

  final BATTLEENDED _value;

  @override
  BATTLEENDED type(BATTLEENDEDTypeEnum type) => this(type: type);

  @override
  BATTLEENDED battleId(String battleId) => this(battleId: battleId);

  @override
  BATTLEENDED seq(int seq) => this(seq: seq);

  @override
  BATTLEENDED at(DateTime at) => this(at: at);

  @override
  BATTLEENDED winner(BATTLEENDEDWinnerEnum winner) => this(winner: winner);

  @override
  BATTLEENDED pointsA(int pointsA) => this(pointsA: pointsA);

  @override
  BATTLEENDED pointsB(int pointsB) => this(pointsB: pointsB);

  @override
  BATTLEENDED decidedByTiebreak(bool decidedByTiebreak) =>
      this(decidedByTiebreak: decidedByTiebreak);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BATTLEENDED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BATTLEENDED(...).copyWith(id: 12, name: "My name")
  /// ````
  BATTLEENDED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? winner = const $CopyWithPlaceholder(),
    Object? pointsA = const $CopyWithPlaceholder(),
    Object? pointsB = const $CopyWithPlaceholder(),
    Object? decidedByTiebreak = const $CopyWithPlaceholder(),
  }) {
    return BATTLEENDED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as BATTLEENDEDTypeEnum,
      battleId: battleId == const $CopyWithPlaceholder()
          ? _value.battleId
          // ignore: cast_nullable_to_non_nullable
          : battleId as String,
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as int,
      at: at == const $CopyWithPlaceholder()
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
      winner: winner == const $CopyWithPlaceholder()
          ? _value.winner
          // ignore: cast_nullable_to_non_nullable
          : winner as BATTLEENDEDWinnerEnum,
      pointsA: pointsA == const $CopyWithPlaceholder()
          ? _value.pointsA
          // ignore: cast_nullable_to_non_nullable
          : pointsA as int,
      pointsB: pointsB == const $CopyWithPlaceholder()
          ? _value.pointsB
          // ignore: cast_nullable_to_non_nullable
          : pointsB as int,
      decidedByTiebreak: decidedByTiebreak == const $CopyWithPlaceholder()
          ? _value.decidedByTiebreak
          // ignore: cast_nullable_to_non_nullable
          : decidedByTiebreak as bool,
    );
  }
}

extension $BATTLEENDEDCopyWith on BATTLEENDED {
  /// Returns a callable class that can be used as follows: `instanceOfBATTLEENDED.copyWith(...)` or like so:`instanceOfBATTLEENDED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BATTLEENDEDCWProxy get copyWith => _$BATTLEENDEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BATTLEENDED _$BATTLEENDEDFromJson(Map<String, dynamic> json) => $checkedCreate(
  'BATTLEENDED',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'type',
        'battleId',
        'seq',
        'at',
        'winner',
        'pointsA',
        'pointsB',
        'decidedByTiebreak',
      ],
    );
    final val = BATTLEENDED(
      type: $checkedConvert(
        'type',
        (v) => $enumDecode(_$BATTLEENDEDTypeEnumEnumMap, v),
      ),
      battleId: $checkedConvert('battleId', (v) => v as String),
      seq: $checkedConvert('seq', (v) => (v as num).toInt()),
      at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
      winner: $checkedConvert(
        'winner',
        (v) => $enumDecode(_$BATTLEENDEDWinnerEnumEnumMap, v),
      ),
      pointsA: $checkedConvert('pointsA', (v) => (v as num).toInt()),
      pointsB: $checkedConvert('pointsB', (v) => (v as num).toInt()),
      decidedByTiebreak: $checkedConvert('decidedByTiebreak', (v) => v as bool),
    );
    return val;
  },
);

Map<String, dynamic> _$BATTLEENDEDToJson(BATTLEENDED instance) =>
    <String, dynamic>{
      'type': _$BATTLEENDEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'winner': _$BATTLEENDEDWinnerEnumEnumMap[instance.winner]!,
      'pointsA': instance.pointsA,
      'pointsB': instance.pointsB,
      'decidedByTiebreak': instance.decidedByTiebreak,
    };

const _$BATTLEENDEDTypeEnumEnumMap = {
  BATTLEENDEDTypeEnum.BATTLE_ENDED: 'BATTLE_ENDED',
};

const _$BATTLEENDEDWinnerEnumEnumMap = {
  BATTLEENDEDWinnerEnum.A: 'A',
  BATTLEENDEDWinnerEnum.B: 'B',
};
