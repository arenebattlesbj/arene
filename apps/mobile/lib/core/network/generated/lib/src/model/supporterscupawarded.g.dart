// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supporterscupawarded.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SUPPORTERSCUPAWARDEDCWProxy {
  SUPPORTERSCUPAWARDED type(SUPPORTERSCUPAWARDEDTypeEnum type);

  SUPPORTERSCUPAWARDED battleId(String battleId);

  SUPPORTERSCUPAWARDED seq(int seq);

  SUPPORTERSCUPAWARDED at(DateTime at);

  SUPPORTERSCUPAWARDED side(SUPPORTERSCUPAWARDEDSideEnum side);

  SUPPORTERSCUPAWARDED energyA(int energyA);

  SUPPORTERSCUPAWARDED energyB(int energyB);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SUPPORTERSCUPAWARDED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SUPPORTERSCUPAWARDED(...).copyWith(id: 12, name: "My name")
  /// ````
  SUPPORTERSCUPAWARDED call({
    SUPPORTERSCUPAWARDEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    SUPPORTERSCUPAWARDEDSideEnum side,
    int energyA,
    int energyB,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSUPPORTERSCUPAWARDED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSUPPORTERSCUPAWARDED.copyWith.fieldName(...)`
class _$SUPPORTERSCUPAWARDEDCWProxyImpl
    implements _$SUPPORTERSCUPAWARDEDCWProxy {
  const _$SUPPORTERSCUPAWARDEDCWProxyImpl(this._value);

  final SUPPORTERSCUPAWARDED _value;

  @override
  SUPPORTERSCUPAWARDED type(SUPPORTERSCUPAWARDEDTypeEnum type) =>
      this(type: type);

  @override
  SUPPORTERSCUPAWARDED battleId(String battleId) => this(battleId: battleId);

  @override
  SUPPORTERSCUPAWARDED seq(int seq) => this(seq: seq);

  @override
  SUPPORTERSCUPAWARDED at(DateTime at) => this(at: at);

  @override
  SUPPORTERSCUPAWARDED side(SUPPORTERSCUPAWARDEDSideEnum side) =>
      this(side: side);

  @override
  SUPPORTERSCUPAWARDED energyA(int energyA) => this(energyA: energyA);

  @override
  SUPPORTERSCUPAWARDED energyB(int energyB) => this(energyB: energyB);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SUPPORTERSCUPAWARDED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SUPPORTERSCUPAWARDED(...).copyWith(id: 12, name: "My name")
  /// ````
  SUPPORTERSCUPAWARDED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? energyA = const $CopyWithPlaceholder(),
    Object? energyB = const $CopyWithPlaceholder(),
  }) {
    return SUPPORTERSCUPAWARDED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as SUPPORTERSCUPAWARDEDTypeEnum,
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
          : side as SUPPORTERSCUPAWARDEDSideEnum,
      energyA: energyA == const $CopyWithPlaceholder()
          ? _value.energyA
          // ignore: cast_nullable_to_non_nullable
          : energyA as int,
      energyB: energyB == const $CopyWithPlaceholder()
          ? _value.energyB
          // ignore: cast_nullable_to_non_nullable
          : energyB as int,
    );
  }
}

extension $SUPPORTERSCUPAWARDEDCopyWith on SUPPORTERSCUPAWARDED {
  /// Returns a callable class that can be used as follows: `instanceOfSUPPORTERSCUPAWARDED.copyWith(...)` or like so:`instanceOfSUPPORTERSCUPAWARDED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SUPPORTERSCUPAWARDEDCWProxy get copyWith =>
      _$SUPPORTERSCUPAWARDEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SUPPORTERSCUPAWARDED _$SUPPORTERSCUPAWARDEDFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SUPPORTERSCUPAWARDED', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'type',
      'battleId',
      'seq',
      'at',
      'side',
      'energyA',
      'energyB',
    ],
  );
  final val = SUPPORTERSCUPAWARDED(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$SUPPORTERSCUPAWARDEDTypeEnumEnumMap, v),
    ),
    battleId: $checkedConvert('battleId', (v) => v as String),
    seq: $checkedConvert('seq', (v) => (v as num).toInt()),
    at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
    side: $checkedConvert(
      'side',
      (v) => $enumDecode(_$SUPPORTERSCUPAWARDEDSideEnumEnumMap, v),
    ),
    energyA: $checkedConvert('energyA', (v) => (v as num).toInt()),
    energyB: $checkedConvert('energyB', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$SUPPORTERSCUPAWARDEDToJson(
  SUPPORTERSCUPAWARDED instance,
) => <String, dynamic>{
  'type': _$SUPPORTERSCUPAWARDEDTypeEnumEnumMap[instance.type]!,
  'battleId': instance.battleId,
  'seq': instance.seq,
  'at': instance.at.toIso8601String(),
  'side': _$SUPPORTERSCUPAWARDEDSideEnumEnumMap[instance.side]!,
  'energyA': instance.energyA,
  'energyB': instance.energyB,
};

const _$SUPPORTERSCUPAWARDEDTypeEnumEnumMap = {
  SUPPORTERSCUPAWARDEDTypeEnum.SUPPORTERS_CUP_AWARDED: 'SUPPORTERS_CUP_AWARDED',
};

const _$SUPPORTERSCUPAWARDEDSideEnumEnumMap = {
  SUPPORTERSCUPAWARDEDSideEnum.A: 'A',
  SUPPORTERSCUPAWARDEDSideEnum.B: 'B',
};
