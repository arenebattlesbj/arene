// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_inventory_item_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalletInventoryItemResponseCWProxy {
  WalletInventoryItemResponse giftId(String giftId);

  WalletInventoryItemResponse quantity(int quantity);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletInventoryItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletInventoryItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletInventoryItemResponse call({String giftId, int quantity});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfWalletInventoryItemResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfWalletInventoryItemResponse.copyWith.fieldName(...)`
class _$WalletInventoryItemResponseCWProxyImpl
    implements _$WalletInventoryItemResponseCWProxy {
  const _$WalletInventoryItemResponseCWProxyImpl(this._value);

  final WalletInventoryItemResponse _value;

  @override
  WalletInventoryItemResponse giftId(String giftId) => this(giftId: giftId);

  @override
  WalletInventoryItemResponse quantity(int quantity) =>
      this(quantity: quantity);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletInventoryItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletInventoryItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletInventoryItemResponse call({
    Object? giftId = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return WalletInventoryItemResponse(
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as String,
      quantity: quantity == const $CopyWithPlaceholder()
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
    );
  }
}

extension $WalletInventoryItemResponseCopyWith on WalletInventoryItemResponse {
  /// Returns a callable class that can be used as follows: `instanceOfWalletInventoryItemResponse.copyWith(...)` or like so:`instanceOfWalletInventoryItemResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalletInventoryItemResponseCWProxy get copyWith =>
      _$WalletInventoryItemResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletInventoryItemResponse _$WalletInventoryItemResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WalletInventoryItemResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['giftId', 'quantity']);
  final val = WalletInventoryItemResponse(
    giftId: $checkedConvert('giftId', (v) => v as String),
    quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$WalletInventoryItemResponseToJson(
  WalletInventoryItemResponse instance,
) => <String, dynamic>{
  'giftId': instance.giftId,
  'quantity': instance.quantity,
};
