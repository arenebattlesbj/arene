// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'performancestarted.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PERFORMANCESTARTEDCWProxy {
  PERFORMANCESTARTED type(PERFORMANCESTARTEDTypeEnum type);

  PERFORMANCESTARTED battleId(String battleId);

  PERFORMANCESTARTED seq(int seq);

  PERFORMANCESTARTED at(DateTime at);

  PERFORMANCESTARTED round(int round);

  PERFORMANCESTARTED side(PERFORMANCESTARTEDSideEnum side);

  PERFORMANCESTARTED endsAt(DateTime endsAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PERFORMANCESTARTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PERFORMANCESTARTED(...).copyWith(id: 12, name: "My name")
  /// ````
  PERFORMANCESTARTED call({
    PERFORMANCESTARTEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    int round,
    PERFORMANCESTARTEDSideEnum side,
    DateTime endsAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPERFORMANCESTARTED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPERFORMANCESTARTED.copyWith.fieldName(...)`
class _$PERFORMANCESTARTEDCWProxyImpl implements _$PERFORMANCESTARTEDCWProxy {
  const _$PERFORMANCESTARTEDCWProxyImpl(this._value);

  final PERFORMANCESTARTED _value;

  @override
  PERFORMANCESTARTED type(PERFORMANCESTARTEDTypeEnum type) => this(type: type);

  @override
  PERFORMANCESTARTED battleId(String battleId) => this(battleId: battleId);

  @override
  PERFORMANCESTARTED seq(int seq) => this(seq: seq);

  @override
  PERFORMANCESTARTED at(DateTime at) => this(at: at);

  @override
  PERFORMANCESTARTED round(int round) => this(round: round);

  @override
  PERFORMANCESTARTED side(PERFORMANCESTARTEDSideEnum side) => this(side: side);

  @override
  PERFORMANCESTARTED endsAt(DateTime endsAt) => this(endsAt: endsAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PERFORMANCESTARTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PERFORMANCESTARTED(...).copyWith(id: 12, name: "My name")
  /// ````
  PERFORMANCESTARTED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? endsAt = const $CopyWithPlaceholder(),
  }) {
    return PERFORMANCESTARTED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as PERFORMANCESTARTEDTypeEnum,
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
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as PERFORMANCESTARTEDSideEnum,
      endsAt: endsAt == const $CopyWithPlaceholder()
          ? _value.endsAt
          // ignore: cast_nullable_to_non_nullable
          : endsAt as DateTime,
    );
  }
}

extension $PERFORMANCESTARTEDCopyWith on PERFORMANCESTARTED {
  /// Returns a callable class that can be used as follows: `instanceOfPERFORMANCESTARTED.copyWith(...)` or like so:`instanceOfPERFORMANCESTARTED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PERFORMANCESTARTEDCWProxy get copyWith =>
      _$PERFORMANCESTARTEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PERFORMANCESTARTED _$PERFORMANCESTARTEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PERFORMANCESTARTED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'round',
          'side',
          'endsAt',
        ],
      );
      final val = PERFORMANCESTARTED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$PERFORMANCESTARTEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        round: $checkedConvert('round', (v) => (v as num).toInt()),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(_$PERFORMANCESTARTEDSideEnumEnumMap, v),
        ),
        endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$PERFORMANCESTARTEDToJson(PERFORMANCESTARTED instance) =>
    <String, dynamic>{
      'type': _$PERFORMANCESTARTEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'round': instance.round,
      'side': _$PERFORMANCESTARTEDSideEnumEnumMap[instance.side]!,
      'endsAt': instance.endsAt.toIso8601String(),
    };

const _$PERFORMANCESTARTEDTypeEnumEnumMap = {
  PERFORMANCESTARTEDTypeEnum.PERFORMANCE_STARTED: 'PERFORMANCE_STARTED',
};

const _$PERFORMANCESTARTEDSideEnumEnumMap = {
  PERFORMANCESTARTEDSideEnum.A: 'A',
  PERFORMANCESTARTEDSideEnum.B: 'B',
};
