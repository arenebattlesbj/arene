// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_history_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalletHistoryResponseCWProxy {
  WalletHistoryResponse items(List<WalletLedgerEntryResponse> items);

  WalletHistoryResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletHistoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletHistoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletHistoryResponse call({
    List<WalletLedgerEntryResponse> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfWalletHistoryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfWalletHistoryResponse.copyWith.fieldName(...)`
class _$WalletHistoryResponseCWProxyImpl
    implements _$WalletHistoryResponseCWProxy {
  const _$WalletHistoryResponseCWProxyImpl(this._value);

  final WalletHistoryResponse _value;

  @override
  WalletHistoryResponse items(List<WalletLedgerEntryResponse> items) =>
      this(items: items);

  @override
  WalletHistoryResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletHistoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletHistoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletHistoryResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return WalletHistoryResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<WalletLedgerEntryResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $WalletHistoryResponseCopyWith on WalletHistoryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfWalletHistoryResponse.copyWith(...)` or like so:`instanceOfWalletHistoryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalletHistoryResponseCWProxy get copyWith =>
      _$WalletHistoryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletHistoryResponse _$WalletHistoryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WalletHistoryResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = WalletHistoryResponse(
    items: $checkedConvert(
      'items',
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

Map<String, dynamic> _$WalletHistoryResponseToJson(
  WalletHistoryResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
