// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battleconfigured.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BATTLECONFIGUREDCWProxy {
  BATTLECONFIGURED type(BATTLECONFIGUREDTypeEnum type);

  BATTLECONFIGURED battleId(String battleId);

  BATTLECONFIGURED seq(int seq);

  BATTLECONFIGURED at(DateTime at);

  BATTLECONFIGURED specialEvent(bool specialEvent);

  BATTLECONFIGURED publicWeightPercent(int publicWeightPercent);

  BATTLECONFIGURED juryWeightPercent(int juryWeightPercent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BATTLECONFIGURED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BATTLECONFIGURED(...).copyWith(id: 12, name: "My name")
  /// ````
  BATTLECONFIGURED call({
    BATTLECONFIGUREDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    bool specialEvent,
    int publicWeightPercent,
    int juryWeightPercent,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBATTLECONFIGURED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBATTLECONFIGURED.copyWith.fieldName(...)`
class _$BATTLECONFIGUREDCWProxyImpl implements _$BATTLECONFIGUREDCWProxy {
  const _$BATTLECONFIGUREDCWProxyImpl(this._value);

  final BATTLECONFIGURED _value;

  @override
  BATTLECONFIGURED type(BATTLECONFIGUREDTypeEnum type) => this(type: type);

  @override
  BATTLECONFIGURED battleId(String battleId) => this(battleId: battleId);

  @override
  BATTLECONFIGURED seq(int seq) => this(seq: seq);

  @override
  BATTLECONFIGURED at(DateTime at) => this(at: at);

  @override
  BATTLECONFIGURED specialEvent(bool specialEvent) =>
      this(specialEvent: specialEvent);

  @override
  BATTLECONFIGURED publicWeightPercent(int publicWeightPercent) =>
      this(publicWeightPercent: publicWeightPercent);

  @override
  BATTLECONFIGURED juryWeightPercent(int juryWeightPercent) =>
      this(juryWeightPercent: juryWeightPercent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BATTLECONFIGURED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BATTLECONFIGURED(...).copyWith(id: 12, name: "My name")
  /// ````
  BATTLECONFIGURED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? specialEvent = const $CopyWithPlaceholder(),
    Object? publicWeightPercent = const $CopyWithPlaceholder(),
    Object? juryWeightPercent = const $CopyWithPlaceholder(),
  }) {
    return BATTLECONFIGURED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as BATTLECONFIGUREDTypeEnum,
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
      specialEvent: specialEvent == const $CopyWithPlaceholder()
          ? _value.specialEvent
          // ignore: cast_nullable_to_non_nullable
          : specialEvent as bool,
      publicWeightPercent: publicWeightPercent == const $CopyWithPlaceholder()
          ? _value.publicWeightPercent
          // ignore: cast_nullable_to_non_nullable
          : publicWeightPercent as int,
      juryWeightPercent: juryWeightPercent == const $CopyWithPlaceholder()
          ? _value.juryWeightPercent
          // ignore: cast_nullable_to_non_nullable
          : juryWeightPercent as int,
    );
  }
}

extension $BATTLECONFIGUREDCopyWith on BATTLECONFIGURED {
  /// Returns a callable class that can be used as follows: `instanceOfBATTLECONFIGURED.copyWith(...)` or like so:`instanceOfBATTLECONFIGURED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BATTLECONFIGUREDCWProxy get copyWith => _$BATTLECONFIGUREDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BATTLECONFIGURED _$BATTLECONFIGUREDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BATTLECONFIGURED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'specialEvent',
          'publicWeightPercent',
          'juryWeightPercent',
        ],
      );
      final val = BATTLECONFIGURED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$BATTLECONFIGUREDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        specialEvent: $checkedConvert('specialEvent', (v) => v as bool),
        publicWeightPercent: $checkedConvert(
          'publicWeightPercent',
          (v) => (v as num).toInt(),
        ),
        juryWeightPercent: $checkedConvert(
          'juryWeightPercent',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BATTLECONFIGUREDToJson(BATTLECONFIGURED instance) =>
    <String, dynamic>{
      'type': _$BATTLECONFIGUREDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'specialEvent': instance.specialEvent,
      'publicWeightPercent': instance.publicWeightPercent,
      'juryWeightPercent': instance.juryWeightPercent,
    };

const _$BATTLECONFIGUREDTypeEnumEnumMap = {
  BATTLECONFIGUREDTypeEnum.BATTLE_CONFIGURED: 'BATTLE_CONFIGURED',
};
