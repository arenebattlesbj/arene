// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_purchase_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftPurchaseDtoCWProxy {
  GiftPurchaseDto giftId(String giftId);

  GiftPurchaseDto idempotencyKey(String idempotencyKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftPurchaseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftPurchaseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftPurchaseDto call({String giftId, String idempotencyKey});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGiftPurchaseDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGiftPurchaseDto.copyWith.fieldName(...)`
class _$GiftPurchaseDtoCWProxyImpl implements _$GiftPurchaseDtoCWProxy {
  const _$GiftPurchaseDtoCWProxyImpl(this._value);

  final GiftPurchaseDto _value;

  @override
  GiftPurchaseDto giftId(String giftId) => this(giftId: giftId);

  @override
  GiftPurchaseDto idempotencyKey(String idempotencyKey) =>
      this(idempotencyKey: idempotencyKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftPurchaseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftPurchaseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftPurchaseDto call({
    Object? giftId = const $CopyWithPlaceholder(),
    Object? idempotencyKey = const $CopyWithPlaceholder(),
  }) {
    return GiftPurchaseDto(
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as String,
      idempotencyKey: idempotencyKey == const $CopyWithPlaceholder()
          ? _value.idempotencyKey
          // ignore: cast_nullable_to_non_nullable
          : idempotencyKey as String,
    );
  }
}

extension $GiftPurchaseDtoCopyWith on GiftPurchaseDto {
  /// Returns a callable class that can be used as follows: `instanceOfGiftPurchaseDto.copyWith(...)` or like so:`instanceOfGiftPurchaseDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftPurchaseDtoCWProxy get copyWith => _$GiftPurchaseDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftPurchaseDto _$GiftPurchaseDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GiftPurchaseDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['giftId', 'idempotencyKey']);
      final val = GiftPurchaseDto(
        giftId: $checkedConvert('giftId', (v) => v as String),
        idempotencyKey: $checkedConvert('idempotencyKey', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$GiftPurchaseDtoToJson(GiftPurchaseDto instance) =>
    <String, dynamic>{
      'giftId': instance.giftId,
      'idempotencyKey': instance.idempotencyKey,
    };
