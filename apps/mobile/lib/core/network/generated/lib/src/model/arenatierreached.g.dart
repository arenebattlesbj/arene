// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'arenatierreached.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ARENATIERREACHEDCWProxy {
  ARENATIERREACHED type(ARENATIERREACHEDTypeEnum type);

  ARENATIERREACHED battleId(String battleId);

  ARENATIERREACHED seq(int seq);

  ARENATIERREACHED at(DateTime at);

  ARENATIERREACHED side(ARENATIERREACHEDSideEnum side);

  ARENATIERREACHED tier(int tier);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ARENATIERREACHED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ARENATIERREACHED(...).copyWith(id: 12, name: "My name")
  /// ````
  ARENATIERREACHED call({
    ARENATIERREACHEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    ARENATIERREACHEDSideEnum side,
    int tier,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfARENATIERREACHED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfARENATIERREACHED.copyWith.fieldName(...)`
class _$ARENATIERREACHEDCWProxyImpl implements _$ARENATIERREACHEDCWProxy {
  const _$ARENATIERREACHEDCWProxyImpl(this._value);

  final ARENATIERREACHED _value;

  @override
  ARENATIERREACHED type(ARENATIERREACHEDTypeEnum type) => this(type: type);

  @override
  ARENATIERREACHED battleId(String battleId) => this(battleId: battleId);

  @override
  ARENATIERREACHED seq(int seq) => this(seq: seq);

  @override
  ARENATIERREACHED at(DateTime at) => this(at: at);

  @override
  ARENATIERREACHED side(ARENATIERREACHEDSideEnum side) => this(side: side);

  @override
  ARENATIERREACHED tier(int tier) => this(tier: tier);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ARENATIERREACHED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ARENATIERREACHED(...).copyWith(id: 12, name: "My name")
  /// ````
  ARENATIERREACHED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? tier = const $CopyWithPlaceholder(),
  }) {
    return ARENATIERREACHED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ARENATIERREACHEDTypeEnum,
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
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as ARENATIERREACHEDSideEnum,
      tier: tier == const $CopyWithPlaceholder()
          ? _value.tier
          // ignore: cast_nullable_to_non_nullable
          : tier as int,
    );
  }
}

extension $ARENATIERREACHEDCopyWith on ARENATIERREACHED {
  /// Returns a callable class that can be used as follows: `instanceOfARENATIERREACHED.copyWith(...)` or like so:`instanceOfARENATIERREACHED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ARENATIERREACHEDCWProxy get copyWith => _$ARENATIERREACHEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ARENATIERREACHED _$ARENATIERREACHEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ARENATIERREACHED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'side', 'tier'],
      );
      final val = ARENATIERREACHED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ARENATIERREACHEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(_$ARENATIERREACHEDSideEnumEnumMap, v),
        ),
        tier: $checkedConvert('tier', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ARENATIERREACHEDToJson(ARENATIERREACHED instance) =>
    <String, dynamic>{
      'type': _$ARENATIERREACHEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'side': _$ARENATIERREACHEDSideEnumEnumMap[instance.side]!,
      'tier': instance.tier,
    };

const _$ARENATIERREACHEDTypeEnumEnumMap = {
  ARENATIERREACHEDTypeEnum.ARENA_TIER_REACHED: 'ARENA_TIER_REACHED',
};

const _$ARENATIERREACHEDSideEnumEnumMap = {
  ARENATIERREACHEDSideEnum.A: 'A',
  ARENATIERREACHEDSideEnum.B: 'B',
};
