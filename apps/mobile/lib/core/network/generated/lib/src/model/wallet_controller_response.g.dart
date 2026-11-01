// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_controller_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalletControllerResponseCWProxy {
  WalletControllerResponse credits(int credits);

  WalletControllerResponse dailyRechargedFcfa(int dailyRechargedFcfa);

  WalletControllerResponse dailyRechargeLimitFcfa(int dailyRechargeLimitFcfa);

  WalletControllerResponse inventory(
    List<WalletInventoryItemResponse> inventory,
  );

  WalletControllerResponse transactions(
    List<WalletLedgerEntryResponse> transactions,
  );

  WalletControllerResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletControllerResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletControllerResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletControllerResponse call({
    int credits,
    int dailyRechargedFcfa,
    int dailyRechargeLimitFcfa,
    List<WalletInventoryItemResponse> inventory,
    List<WalletLedgerEntryResponse> transactions,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfWalletControllerResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfWalletControllerResponse.copyWith.fieldName(...)`
class _$WalletControllerResponseCWProxyImpl
    implements _$WalletControllerResponseCWProxy {
  const _$WalletControllerResponseCWProxyImpl(this._value);

  final WalletControllerResponse _value;

  @override
  WalletControllerResponse credits(int credits) => this(credits: credits);

  @override
  WalletControllerResponse dailyRechargedFcfa(int dailyRechargedFcfa) =>
      this(dailyRechargedFcfa: dailyRechargedFcfa);

  @override
  WalletControllerResponse dailyRechargeLimitFcfa(int dailyRechargeLimitFcfa) =>
      this(dailyRechargeLimitFcfa: dailyRechargeLimitFcfa);

  @override
  WalletControllerResponse inventory(
    List<WalletInventoryItemResponse> inventory,
  ) => this(inventory: inventory);

  @override
  WalletControllerResponse transactions(
    List<WalletLedgerEntryResponse> transactions,
  ) => this(transactions: transactions);

  @override
  WalletControllerResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletControllerResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletControllerResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletControllerResponse call({
    Object? credits = const $CopyWithPlaceholder(),
    Object? dailyRechargedFcfa = const $CopyWithPlaceholder(),
    Object? dailyRechargeLimitFcfa = const $CopyWithPlaceholder(),
    Object? inventory = const $CopyWithPlaceholder(),
    Object? transactions = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return WalletControllerResponse(
      credits: credits == const $CopyWithPlaceholder()
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int,
      dailyRechargedFcfa: dailyRechargedFcfa == const $CopyWithPlaceholder()
          ? _value.dailyRechargedFcfa
          // ignore: cast_nullable_to_non_nullable
          : dailyRechargedFcfa as int,
      dailyRechargeLimitFcfa:
          dailyRechargeLimitFcfa == const $CopyWithPlaceholder()
          ? _value.dailyRechargeLimitFcfa
          // ignore: cast_nullable_to_non_nullable
          : dailyRechargeLimitFcfa as int,
      inventory: inventory == const $CopyWithPlaceholder()
          ? _value.inventory
          // ignore: cast_nullable_to_non_nullable
          : inventory as List<WalletInventoryItemResponse>,
      transactions: transactions == const $CopyWithPlaceholder()
          ? _value.transactions
          // ignore: cast_nullable_to_non_nullable
          : transactions as List<WalletLedgerEntryResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $WalletControllerResponseCopyWith on WalletControllerResponse {
  /// Returns a callable class that can be used as follows: `instanceOfWalletControllerResponse.copyWith(...)` or like so:`instanceOfWalletControllerResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalletControllerResponseCWProxy get copyWith =>
      _$WalletControllerResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletControllerResponse _$WalletControllerResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WalletControllerResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'credits',
      'dailyRechargedFcfa',
      'dailyRechargeLimitFcfa',
      'inventory',
      'transactions',
      'nextCursor',
    ],
  );
  final val = WalletControllerResponse(
    credits: $checkedConvert('credits', (v) => (v as num).toInt()),
    dailyRechargedFcfa: $checkedConvert(
      'dailyRechargedFcfa',
      (v) => (v as num).toInt(),
    ),
    dailyRechargeLimitFcfa: $checkedConvert(
      'dailyRechargeLimitFcfa',
      (v) => (v as num).toInt(),
    ),
    inventory: $checkedConvert(
      'inventory',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                WalletInventoryItemResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    transactions: $checkedConvert(
      'transactions',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                WalletLedgerEntryResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$WalletControllerResponseToJson(
  WalletControllerResponse instance,
) => <String, dynamic>{
  'credits': instance.credits,
  'dailyRechargedFcfa': instance.dailyRechargedFcfa,
  'dailyRechargeLimitFcfa': instance.dailyRechargeLimitFcfa,
  'inventory': instance.inventory.map((e) => e.toJson()).toList(),
  'transactions': instance.transactions.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
