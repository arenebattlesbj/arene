// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roundresumed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ROUNDRESUMEDCWProxy {
  ROUNDRESUMED type(ROUNDRESUMEDTypeEnum type);

  ROUNDRESUMED battleId(String battleId);

  ROUNDRESUMED seq(int seq);

  ROUNDRESUMED at(DateTime at);

  ROUNDRESUMED round(int round);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDRESUMED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDRESUMED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDRESUMED call({
    ROUNDRESUMEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    int round,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfROUNDRESUMED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfROUNDRESUMED.copyWith.fieldName(...)`
class _$ROUNDRESUMEDCWProxyImpl implements _$ROUNDRESUMEDCWProxy {
  const _$ROUNDRESUMEDCWProxyImpl(this._value);

  final ROUNDRESUMED _value;

  @override
  ROUNDRESUMED type(ROUNDRESUMEDTypeEnum type) => this(type: type);

  @override
  ROUNDRESUMED battleId(String battleId) => this(battleId: battleId);

  @override
  ROUNDRESUMED seq(int seq) => this(seq: seq);

  @override
  ROUNDRESUMED at(DateTime at) => this(at: at);

  @override
  ROUNDRESUMED round(int round) => this(round: round);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDRESUMED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDRESUMED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDRESUMED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
  }) {
    return ROUNDRESUMED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ROUNDRESUMEDTypeEnum,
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
    );
  }
}

extension $ROUNDRESUMEDCopyWith on ROUNDRESUMED {
  /// Returns a callable class that can be used as follows: `instanceOfROUNDRESUMED.copyWith(...)` or like so:`instanceOfROUNDRESUMED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ROUNDRESUMEDCWProxy get copyWith => _$ROUNDRESUMEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ROUNDRESUMED _$ROUNDRESUMEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ROUNDRESUMED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'round'],
      );
      final val = ROUNDRESUMED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ROUNDRESUMEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        round: $checkedConvert('round', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ROUNDRESUMEDToJson(ROUNDRESUMED instance) =>
    <String, dynamic>{
      'type': _$ROUNDRESUMEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'round': instance.round,
    };

const _$ROUNDRESUMEDTypeEnumEnumMap = {
  ROUNDRESUMEDTypeEnum.ROUND_RESUMED: 'ROUND_RESUMED',
};
