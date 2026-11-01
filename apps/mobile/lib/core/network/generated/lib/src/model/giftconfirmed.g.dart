// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'giftconfirmed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GIFTCONFIRMEDCWProxy {
  GIFTCONFIRMED type(GIFTCONFIRMEDTypeEnum type);

  GIFTCONFIRMED battleId(String battleId);

  GIFTCONFIRMED seq(int seq);

  GIFTCONFIRMED at(DateTime at);

  GIFTCONFIRMED giftId(String giftId);

  GIFTCONFIRMED side(GIFTCONFIRMEDSideEnum side);

  GIFTCONFIRMED donorName(String donorName);

  GIFTCONFIRMED itemCode(String itemCode);

  GIFTCONFIRMED giftTier(GIFTCONFIRMEDGiftTierEnum giftTier);

  GIFTCONFIRMED energyGain(int energyGain);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GIFTCONFIRMED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GIFTCONFIRMED(...).copyWith(id: 12, name: "My name")
  /// ````
  GIFTCONFIRMED call({
    GIFTCONFIRMEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    String giftId,
    GIFTCONFIRMEDSideEnum side,
    String donorName,
    String itemCode,
    GIFTCONFIRMEDGiftTierEnum giftTier,
    int energyGain,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGIFTCONFIRMED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGIFTCONFIRMED.copyWith.fieldName(...)`
class _$GIFTCONFIRMEDCWProxyImpl implements _$GIFTCONFIRMEDCWProxy {
  const _$GIFTCONFIRMEDCWProxyImpl(this._value);

  final GIFTCONFIRMED _value;

  @override
  GIFTCONFIRMED type(GIFTCONFIRMEDTypeEnum type) => this(type: type);

  @override
  GIFTCONFIRMED battleId(String battleId) => this(battleId: battleId);

  @override
  GIFTCONFIRMED seq(int seq) => this(seq: seq);

  @override
  GIFTCONFIRMED at(DateTime at) => this(at: at);

  @override
  GIFTCONFIRMED giftId(String giftId) => this(giftId: giftId);

  @override
  GIFTCONFIRMED side(GIFTCONFIRMEDSideEnum side) => this(side: side);

  @override
  GIFTCONFIRMED donorName(String donorName) => this(donorName: donorName);

  @override
  GIFTCONFIRMED itemCode(String itemCode) => this(itemCode: itemCode);

  @override
  GIFTCONFIRMED giftTier(GIFTCONFIRMEDGiftTierEnum giftTier) =>
      this(giftTier: giftTier);

  @override
  GIFTCONFIRMED energyGain(int energyGain) => this(energyGain: energyGain);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GIFTCONFIRMED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GIFTCONFIRMED(...).copyWith(id: 12, name: "My name")
  /// ````
  GIFTCONFIRMED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? giftId = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? donorName = const $CopyWithPlaceholder(),
    Object? itemCode = const $CopyWithPlaceholder(),
    Object? giftTier = const $CopyWithPlaceholder(),
    Object? energyGain = const $CopyWithPlaceholder(),
  }) {
    return GIFTCONFIRMED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as GIFTCONFIRMEDTypeEnum,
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
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as String,
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as GIFTCONFIRMEDSideEnum,
      donorName: donorName == const $CopyWithPlaceholder()
          ? _value.donorName
          // ignore: cast_nullable_to_non_nullable
          : donorName as String,
      itemCode: itemCode == const $CopyWithPlaceholder()
          ? _value.itemCode
          // ignore: cast_nullable_to_non_nullable
          : itemCode as String,
      giftTier: giftTier == const $CopyWithPlaceholder()
          ? _value.giftTier
          // ignore: cast_nullable_to_non_nullable
          : giftTier as GIFTCONFIRMEDGiftTierEnum,
      energyGain: energyGain == const $CopyWithPlaceholder()
          ? _value.energyGain
          // ignore: cast_nullable_to_non_nullable
          : energyGain as int,
    );
  }
}

extension $GIFTCONFIRMEDCopyWith on GIFTCONFIRMED {
  /// Returns a callable class that can be used as follows: `instanceOfGIFTCONFIRMED.copyWith(...)` or like so:`instanceOfGIFTCONFIRMED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GIFTCONFIRMEDCWProxy get copyWith => _$GIFTCONFIRMEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GIFTCONFIRMED _$GIFTCONFIRMEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GIFTCONFIRMED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'giftId',
          'side',
          'donorName',
          'itemCode',
          'giftTier',
          'energyGain',
        ],
      );
      final val = GIFTCONFIRMED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$GIFTCONFIRMEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        giftId: $checkedConvert('giftId', (v) => v as String),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(_$GIFTCONFIRMEDSideEnumEnumMap, v),
        ),
        donorName: $checkedConvert('donorName', (v) => v as String),
        itemCode: $checkedConvert('itemCode', (v) => v as String),
        giftTier: $checkedConvert(
          'giftTier',
          (v) => $enumDecode(_$GIFTCONFIRMEDGiftTierEnumEnumMap, v),
        ),
        energyGain: $checkedConvert('energyGain', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$GIFTCONFIRMEDToJson(GIFTCONFIRMED instance) =>
    <String, dynamic>{
      'type': _$GIFTCONFIRMEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'giftId': instance.giftId,
      'side': _$GIFTCONFIRMEDSideEnumEnumMap[instance.side]!,
      'donorName': instance.donorName,
      'itemCode': instance.itemCode,
      'giftTier': _$GIFTCONFIRMEDGiftTierEnumEnumMap[instance.giftTier]!,
      'energyGain': instance.energyGain,
    };

const _$GIFTCONFIRMEDTypeEnumEnumMap = {
  GIFTCONFIRMEDTypeEnum.GIFT_CONFIRMED: 'GIFT_CONFIRMED',
};

const _$GIFTCONFIRMEDSideEnumEnumMap = {
  GIFTCONFIRMEDSideEnum.A: 'A',
  GIFTCONFIRMEDSideEnum.B: 'B',
};

const _$GIFTCONFIRMEDGiftTierEnumEnumMap = {
  GIFTCONFIRMEDGiftTierEnum.STANDARD: 'STANDARD',
  GIFTCONFIRMEDGiftTierEnum.RARE: 'RARE',
  GIFTCONFIRMEDGiftTierEnum.LEGENDARY: 'LEGENDARY',
};
