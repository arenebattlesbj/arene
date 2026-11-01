// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roundstarted.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ROUNDSTARTEDCWProxy {
  ROUNDSTARTED type(ROUNDSTARTEDTypeEnum type);

  ROUNDSTARTED battleId(String battleId);

  ROUNDSTARTED seq(int seq);

  ROUNDSTARTED at(DateTime at);

  ROUNDSTARTED round(int round);

  ROUNDSTARTED weight(int weight);

  ROUNDSTARTED kind(ROUNDSTARTEDKindEnum kind);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDSTARTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDSTARTED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDSTARTED call({
    ROUNDSTARTEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    int round,
    int weight,
    ROUNDSTARTEDKindEnum kind,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfROUNDSTARTED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfROUNDSTARTED.copyWith.fieldName(...)`
class _$ROUNDSTARTEDCWProxyImpl implements _$ROUNDSTARTEDCWProxy {
  const _$ROUNDSTARTEDCWProxyImpl(this._value);

  final ROUNDSTARTED _value;

  @override
  ROUNDSTARTED type(ROUNDSTARTEDTypeEnum type) => this(type: type);

  @override
  ROUNDSTARTED battleId(String battleId) => this(battleId: battleId);

  @override
  ROUNDSTARTED seq(int seq) => this(seq: seq);

  @override
  ROUNDSTARTED at(DateTime at) => this(at: at);

  @override
  ROUNDSTARTED round(int round) => this(round: round);

  @override
  ROUNDSTARTED weight(int weight) => this(weight: weight);

  @override
  ROUNDSTARTED kind(ROUNDSTARTEDKindEnum kind) => this(kind: kind);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDSTARTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDSTARTED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDSTARTED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
    Object? weight = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
  }) {
    return ROUNDSTARTED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ROUNDSTARTEDTypeEnum,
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
      round: round == const $CopyWithPlaceholder()
          ? _value.round
          // ignore: cast_nullable_to_non_nullable
          : round as int,
      weight: weight == const $CopyWithPlaceholder()
          ? _value.weight
          // ignore: cast_nullable_to_non_nullable
          : weight as int,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ROUNDSTARTEDKindEnum,
    );
  }
}

extension $ROUNDSTARTEDCopyWith on ROUNDSTARTED {
  /// Returns a callable class that can be used as follows: `instanceOfROUNDSTARTED.copyWith(...)` or like so:`instanceOfROUNDSTARTED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ROUNDSTARTEDCWProxy get copyWith => _$ROUNDSTARTEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ROUNDSTARTED _$ROUNDSTARTEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ROUNDSTARTED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'round',
          'weight',
          'kind',
        ],
      );
      final val = ROUNDSTARTED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ROUNDSTARTEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        round: $checkedConvert('round', (v) => (v as num).toInt()),
        weight: $checkedConvert('weight', (v) => (v as num).toInt()),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$ROUNDSTARTEDKindEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ROUNDSTARTEDToJson(ROUNDSTARTED instance) =>
    <String, dynamic>{
      'type': _$ROUNDSTARTEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'round': instance.round,
      'weight': instance.weight,
      'kind': _$ROUNDSTARTEDKindEnumEnumMap[instance.kind]!,
    };

const _$ROUNDSTARTEDTypeEnumEnumMap = {
  ROUNDSTARTEDTypeEnum.ROUND_STARTED: 'ROUND_STARTED',
};

const _$ROUNDSTARTEDKindEnumEnumMap = {
  ROUNDSTARTEDKindEnum.NORMAL: 'NORMAL',
  ROUNDSTARTEDKindEnum.TIEBREAK: 'TIEBREAK',
};
