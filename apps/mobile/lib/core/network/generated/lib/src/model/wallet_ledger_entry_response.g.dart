// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_ledger_entry_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalletLedgerEntryResponseCWProxy {
  WalletLedgerEntryResponse id(String id);

  WalletLedgerEntryResponse receiptNumber(String receiptNumber);

  WalletLedgerEntryResponse operation(
    WalletLedgerEntryResponseOperationEnum operation,
  );

  WalletLedgerEntryResponse creditDelta(int creditDelta);

  WalletLedgerEntryResponse amountFcfa(int amountFcfa);

  WalletLedgerEntryResponse description(String description);

  WalletLedgerEntryResponse giftId(String? giftId);

  WalletLedgerEntryResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletLedgerEntryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletLedgerEntryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletLedgerEntryResponse call({
    String id,
    String receiptNumber,
    WalletLedgerEntryResponseOperationEnum operation,
    int creditDelta,
    int amountFcfa,
    String description,
    String? giftId,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfWalletLedgerEntryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfWalletLedgerEntryResponse.copyWith.fieldName(...)`
class _$WalletLedgerEntryResponseCWProxyImpl
    implements _$WalletLedgerEntryResponseCWProxy {
  const _$WalletLedgerEntryResponseCWProxyImpl(this._value);

  final WalletLedgerEntryResponse _value;

  @override
  WalletLedgerEntryResponse id(String id) => this(id: id);

  @override
  WalletLedgerEntryResponse receiptNumber(String receiptNumber) =>
      this(receiptNumber: receiptNumber);

  @override
  WalletLedgerEntryResponse operation(
    WalletLedgerEntryResponseOperationEnum operation,
  ) => this(operation: operation);

  @override
  WalletLedgerEntryResponse creditDelta(int creditDelta) =>
      this(creditDelta: creditDelta);

  @override
  WalletLedgerEntryResponse amountFcfa(int amountFcfa) =>
      this(amountFcfa: amountFcfa);

  @override
  WalletLedgerEntryResponse description(String description) =>
      this(description: description);

  @override
  WalletLedgerEntryResponse giftId(String? giftId) => this(giftId: giftId);

  @override
  WalletLedgerEntryResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletLedgerEntryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletLedgerEntryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletLedgerEntryResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? receiptNumber = const $CopyWithPlaceholder(),
    Object? operation = const $CopyWithPlaceholder(),
    Object? creditDelta = const $CopyWithPlaceholder(),
    Object? amountFcfa = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? giftId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return WalletLedgerEntryResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      receiptNumber: receiptNumber == const $CopyWithPlaceholder()
          ? _value.receiptNumber
          // ignore: cast_nullable_to_non_nullable
          : receiptNumber as String,
      operation: operation == const $CopyWithPlaceholder()
          ? _value.operation
          // ignore: cast_nullable_to_non_nullable
          : operation as WalletLedgerEntryResponseOperationEnum,
      creditDelta: creditDelta == const $CopyWithPlaceholder()
          ? _value.creditDelta
          // ignore: cast_nullable_to_non_nullable
          : creditDelta as int,
      amountFcfa: amountFcfa == const $CopyWithPlaceholder()
          ? _value.amountFcfa
          // ignore: cast_nullable_to_non_nullable
          : amountFcfa as int,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String,
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $WalletLedgerEntryResponseCopyWith on WalletLedgerEntryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfWalletLedgerEntryResponse.copyWith(...)` or like so:`instanceOfWalletLedgerEntryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalletLedgerEntryResponseCWProxy get copyWith =>
      _$WalletLedgerEntryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletLedgerEntryResponse _$WalletLedgerEntryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WalletLedgerEntryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'receiptNumber',
      'operation',
      'creditDelta',
      'amountFcfa',
      'description',
      'giftId',
      'createdAt',
    ],
  );
  final val = WalletLedgerEntryResponse(
    id: $checkedConvert('id', (v) => v as String),
    receiptNumber: $checkedConvert('receiptNumber', (v) => v as String),
    operation: $checkedConvert(
      'operation',
      (v) => $enumDecode(_$WalletLedgerEntryResponseOperationEnumEnumMap, v),
    ),
    creditDelta: $checkedConvert('creditDelta', (v) => (v as num).toInt()),
    amountFcfa: $checkedConvert('amountFcfa', (v) => (v as num).toInt()),
    description: $checkedConvert('description', (v) => v as String),
    giftId: $checkedConvert('giftId', (v) => v as String?),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$WalletLedgerEntryResponseToJson(
  WalletLedgerEntryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'receiptNumber': instance.receiptNumber,
  'operation':
      _$WalletLedgerEntryResponseOperationEnumEnumMap[instance.operation]!,
  'creditDelta': instance.creditDelta,
  'amountFcfa': instance.amountFcfa,
  'description': instance.description,
  'giftId': instance.giftId,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$WalletLedgerEntryResponseOperationEnumEnumMap = {
  WalletLedgerEntryResponseOperationEnum.recharge: 'recharge',
  WalletLedgerEntryResponseOperationEnum.giftPurchase: 'gift_purchase',
  WalletLedgerEntryResponseOperationEnum.giftSend: 'gift_send',
  WalletLedgerEntryResponseOperationEnum.refund: 'refund',
};
