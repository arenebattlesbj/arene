// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftDtoCWProxy {
  GiftDto giftId(String giftId);

  GiftDto side(GiftDtoSideEnum side);

  GiftDto donorId(String donorId);

  GiftDto donorName(String donorName);

  GiftDto itemCode(String itemCode);

  GiftDto giftTier(GiftDtoGiftTierEnum giftTier);

  GiftDto energyGain(num energyGain);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftDto call({
    String giftId,
    GiftDtoSideEnum side,
    String donorId,
    String donorName,
    String itemCode,
    GiftDtoGiftTierEnum giftTier,
    num energyGain,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGiftDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGiftDto.copyWith.fieldName(...)`
class _$GiftDtoCWProxyImpl implements _$GiftDtoCWProxy {
  const _$GiftDtoCWProxyImpl(this._value);

  final GiftDto _value;

  @override
  GiftDto giftId(String giftId) => this(giftId: giftId);

  @override
  GiftDto side(GiftDtoSideEnum side) => this(side: side);

  @override
  GiftDto donorId(String donorId) => this(donorId: donorId);

  @override
  GiftDto donorName(String donorName) => this(donorName: donorName);

  @override
  GiftDto itemCode(String itemCode) => this(itemCode: itemCode);

  @override
  GiftDto giftTier(GiftDtoGiftTierEnum giftTier) => this(giftTier: giftTier);

  @override
  GiftDto energyGain(num energyGain) => this(energyGain: energyGain);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftDto call({
    Object? giftId = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? donorId = const $CopyWithPlaceholder(),
    Object? donorName = const $CopyWithPlaceholder(),
    Object? itemCode = const $CopyWithPlaceholder(),
    Object? giftTier = const $CopyWithPlaceholder(),
    Object? energyGain = const $CopyWithPlaceholder(),
  }) {
    return GiftDto(
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as String,
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as GiftDtoSideEnum,
      donorId: donorId == const $CopyWithPlaceholder()
          ? _value.donorId
          // ignore: cast_nullable_to_non_nullable
          : donorId as String,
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
          : giftTier as GiftDtoGiftTierEnum,
      energyGain: energyGain == const $CopyWithPlaceholder()
          ? _value.energyGain
          // ignore: cast_nullable_to_non_nullable
          : energyGain as num,
    );
  }
}

extension $GiftDtoCopyWith on GiftDto {
  /// Returns a callable class that can be used as follows: `instanceOfGiftDto.copyWith(...)` or like so:`instanceOfGiftDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftDtoCWProxy get copyWith => _$GiftDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftDto _$GiftDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GiftDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'giftId',
          'side',
          'donorId',
          'donorName',
          'itemCode',
          'giftTier',
          'energyGain',
        ],
      );
      final val = GiftDto(
        giftId: $checkedConvert('giftId', (v) => v as String),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(_$GiftDtoSideEnumEnumMap, v),
        ),
        donorId: $checkedConvert('donorId', (v) => v as String),
        donorName: $checkedConvert('donorName', (v) => v as String),
        itemCode: $checkedConvert('itemCode', (v) => v as String),
        giftTier: $checkedConvert(
          'giftTier',
          (v) => $enumDecode(_$GiftDtoGiftTierEnumEnumMap, v),
        ),
        energyGain: $checkedConvert('energyGain', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$GiftDtoToJson(GiftDto instance) => <String, dynamic>{
  'giftId': instance.giftId,
  'side': _$GiftDtoSideEnumEnumMap[instance.side]!,
  'donorId': instance.donorId,
  'donorName': instance.donorName,
  'itemCode': instance.itemCode,
  'giftTier': _$GiftDtoGiftTierEnumEnumMap[instance.giftTier]!,
  'energyGain': instance.energyGain,
};

const _$GiftDtoSideEnumEnumMap = {
  GiftDtoSideEnum.A: 'A',
  GiftDtoSideEnum.B: 'B',
};

const _$GiftDtoGiftTierEnumEnumMap = {
  GiftDtoGiftTierEnum.STANDARD: 'STANDARD',
  GiftDtoGiftTierEnum.RARE: 'RARE',
  GiftDtoGiftTierEnum.LEGENDARY: 'LEGENDARY',
};
