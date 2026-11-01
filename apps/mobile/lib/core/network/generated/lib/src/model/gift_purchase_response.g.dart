// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_purchase_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftPurchaseResponseCWProxy {
  GiftPurchaseResponse transaction(WalletLedgerEntryResponse transaction);

  GiftPurchaseResponse credits(int credits);

  GiftPurchaseResponse inventory(List<WalletInventoryItemResponse> inventory);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftPurchaseResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftPurchaseResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftPurchaseResponse call({
    WalletLedgerEntryResponse transaction,
    int credits,
    List<WalletInventoryItemResponse> inventory,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGiftPurchaseResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGiftPurchaseResponse.copyWith.fieldName(...)`
class _$GiftPurchaseResponseCWProxyImpl
    implements _$GiftPurchaseResponseCWProxy {
  const _$GiftPurchaseResponseCWProxyImpl(this._value);

  final GiftPurchaseResponse _value;

  @override
  GiftPurchaseResponse transaction(WalletLedgerEntryResponse transaction) =>
      this(transaction: transaction);

  @override
  GiftPurchaseResponse credits(int credits) => this(credits: credits);

  @override
  GiftPurchaseResponse inventory(List<WalletInventoryItemResponse> inventory) =>
      this(inventory: inventory);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftPurchaseResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftPurchaseResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftPurchaseResponse call({
    Object? transaction = const $CopyWithPlaceholder(),
    Object? credits = const $CopyWithPlaceholder(),
    Object? inventory = const $CopyWithPlaceholder(),
  }) {
    return GiftPurchaseResponse(
      transaction: transaction == const $CopyWithPlaceholder()
          ? _value.transaction
          // ignore: cast_nullable_to_non_nullable
          : transaction as WalletLedgerEntryResponse,
      credits: credits == const $CopyWithPlaceholder()
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int,
      inventory: inventory == const $CopyWithPlaceholder()
          ? _value.inventory
          // ignore: cast_nullable_to_non_nullable
          : inventory as List<WalletInventoryItemResponse>,
    );
  }
}

extension $GiftPurchaseResponseCopyWith on GiftPurchaseResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGiftPurchaseResponse.copyWith(...)` or like so:`instanceOfGiftPurchaseResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftPurchaseResponseCWProxy get copyWith =>
      _$GiftPurchaseResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftPurchaseResponse _$GiftPurchaseResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftPurchaseResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['transaction', 'credits', 'inventory']);
  final val = GiftPurchaseResponse(
    transaction: $checkedConvert(
      'transaction',
      (v) => WalletLedgerEntryResponse.fromJson(v as Map<String, dynamic>),
    ),
    credits: $checkedConvert('credits', (v) => (v as num).toInt()),
    inventory: $checkedConvert(
      'inventory',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                WalletInventoryItemResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$GiftPurchaseResponseToJson(
  GiftPurchaseResponse instance,
) => <String, dynamic>{
  'transaction': instance.transaction.toJson(),
  'credits': instance.credits,
  'inventory': instance.inventory.map((e) => e.toJson()).toList(),
};
