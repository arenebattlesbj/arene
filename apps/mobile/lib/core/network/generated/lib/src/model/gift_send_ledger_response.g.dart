// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_send_ledger_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftSendLedgerResponseCWProxy {
  GiftSendLedgerResponse id(String id);

  GiftSendLedgerResponse receiptNumber(String receiptNumber);

  GiftSendLedgerResponse operation(
    GiftSendLedgerResponseOperationEnum operation,
  );

  GiftSendLedgerResponse creditDelta(num creditDelta);

  GiftSendLedgerResponse amountFcfa(num amountFcfa);

  GiftSendLedgerResponse description(String description);

  GiftSendLedgerResponse giftId(Object? giftId);

  GiftSendLedgerResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftSendLedgerResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftSendLedgerResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftSendLedgerResponse call({
    String id,
    String receiptNumber,
    GiftSendLedgerResponseOperationEnum operation,
    num creditDelta,
    num amountFcfa,
    String description,
    Object? giftId,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGiftSendLedgerResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGiftSendLedgerResponse.copyWith.fieldName(...)`
class _$GiftSendLedgerResponseCWProxyImpl
    implements _$GiftSendLedgerResponseCWProxy {
  const _$GiftSendLedgerResponseCWProxyImpl(this._value);

  final GiftSendLedgerResponse _value;

  @override
  GiftSendLedgerResponse id(String id) => this(id: id);

  @override
  GiftSendLedgerResponse receiptNumber(String receiptNumber) =>
      this(receiptNumber: receiptNumber);

  @override
  GiftSendLedgerResponse operation(
    GiftSendLedgerResponseOperationEnum operation,
  ) => this(operation: operation);

  @override
  GiftSendLedgerResponse creditDelta(num creditDelta) =>
      this(creditDelta: creditDelta);

  @override
  GiftSendLedgerResponse amountFcfa(num amountFcfa) =>
      this(amountFcfa: amountFcfa);

  @override
  GiftSendLedgerResponse description(String description) =>
      this(description: description);

  @override
  GiftSendLedgerResponse giftId(Object? giftId) => this(giftId: giftId);

  @override
  GiftSendLedgerResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftSendLedgerResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftSendLedgerResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftSendLedgerResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? receiptNumber = const $CopyWithPlaceholder(),
    Object? operation = const $CopyWithPlaceholder(),
    Object? creditDelta = const $CopyWithPlaceholder(),
    Object? amountFcfa = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? giftId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return GiftSendLedgerResponse(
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
          : operation as GiftSendLedgerResponseOperationEnum,
      creditDelta: creditDelta == const $CopyWithPlaceholder()
          ? _value.creditDelta
          // ignore: cast_nullable_to_non_nullable
          : creditDelta as num,
      amountFcfa: amountFcfa == const $CopyWithPlaceholder()
          ? _value.amountFcfa
          // ignore: cast_nullable_to_non_nullable
          : amountFcfa as num,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String,
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as Object?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $GiftSendLedgerResponseCopyWith on GiftSendLedgerResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGiftSendLedgerResponse.copyWith(...)` or like so:`instanceOfGiftSendLedgerResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftSendLedgerResponseCWProxy get copyWith =>
      _$GiftSendLedgerResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftSendLedgerResponse _$GiftSendLedgerResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftSendLedgerResponse', json, ($checkedConvert) {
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
  final val = GiftSendLedgerResponse(
    id: $checkedConvert('id', (v) => v as String),
    receiptNumber: $checkedConvert('receiptNumber', (v) => v as String),
    operation: $checkedConvert(
      'operation',
      (v) => $enumDecode(_$GiftSendLedgerResponseOperationEnumEnumMap, v),
    ),
    creditDelta: $checkedConvert('creditDelta', (v) => v as num),
    amountFcfa: $checkedConvert('amountFcfa', (v) => v as num),
    description: $checkedConvert('description', (v) => v as String),
    giftId: $checkedConvert('giftId', (v) => v),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$GiftSendLedgerResponseToJson(
  GiftSendLedgerResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'receiptNumber': instance.receiptNumber,
  'operation':
      _$GiftSendLedgerResponseOperationEnumEnumMap[instance.operation]!,
  'creditDelta': instance.creditDelta,
  'amountFcfa': instance.amountFcfa,
  'description': instance.description,
  'giftId': instance.giftId,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$GiftSendLedgerResponseOperationEnumEnumMap = {
  GiftSendLedgerResponseOperationEnum.giftSend: 'gift_send',
};
