// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_send_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftSendResponseCWProxy {
  GiftSendResponse transaction(GiftSendLedgerResponse transaction);

  GiftSendResponse replay(bool replay);

  GiftSendResponse energyGain(num energyGain);

  GiftSendResponse eventSeq(num eventSeq);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftSendResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftSendResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftSendResponse call({
    GiftSendLedgerResponse transaction,
    bool replay,
    num energyGain,
    num eventSeq,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGiftSendResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGiftSendResponse.copyWith.fieldName(...)`
class _$GiftSendResponseCWProxyImpl implements _$GiftSendResponseCWProxy {
  const _$GiftSendResponseCWProxyImpl(this._value);

  final GiftSendResponse _value;

  @override
  GiftSendResponse transaction(GiftSendLedgerResponse transaction) =>
      this(transaction: transaction);

  @override
  GiftSendResponse replay(bool replay) => this(replay: replay);

  @override
  GiftSendResponse energyGain(num energyGain) => this(energyGain: energyGain);

  @override
  GiftSendResponse eventSeq(num eventSeq) => this(eventSeq: eventSeq);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftSendResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftSendResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftSendResponse call({
    Object? transaction = const $CopyWithPlaceholder(),
    Object? replay = const $CopyWithPlaceholder(),
    Object? energyGain = const $CopyWithPlaceholder(),
    Object? eventSeq = const $CopyWithPlaceholder(),
  }) {
    return GiftSendResponse(
      transaction: transaction == const $CopyWithPlaceholder()
          ? _value.transaction
          // ignore: cast_nullable_to_non_nullable
          : transaction as GiftSendLedgerResponse,
      replay: replay == const $CopyWithPlaceholder()
          ? _value.replay
          // ignore: cast_nullable_to_non_nullable
          : replay as bool,
      energyGain: energyGain == const $CopyWithPlaceholder()
          ? _value.energyGain
          // ignore: cast_nullable_to_non_nullable
          : energyGain as num,
      eventSeq: eventSeq == const $CopyWithPlaceholder()
          ? _value.eventSeq
          // ignore: cast_nullable_to_non_nullable
          : eventSeq as num,
    );
  }
}

extension $GiftSendResponseCopyWith on GiftSendResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGiftSendResponse.copyWith(...)` or like so:`instanceOfGiftSendResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftSendResponseCWProxy get copyWith => _$GiftSendResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftSendResponse _$GiftSendResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GiftSendResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['transaction', 'replay', 'energyGain', 'eventSeq'],
      );
      final val = GiftSendResponse(
        transaction: $checkedConvert(
          'transaction',
          (v) => GiftSendLedgerResponse.fromJson(v as Map<String, dynamic>),
        ),
        replay: $checkedConvert('replay', (v) => v as bool),
        energyGain: $checkedConvert('energyGain', (v) => v as num),
        eventSeq: $checkedConvert('eventSeq', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$GiftSendResponseToJson(GiftSendResponse instance) =>
    <String, dynamic>{
      'transaction': instance.transaction.toJson(),
      'replay': instance.replay,
      'energyGain': instance.energyGain,
      'eventSeq': instance.eventSeq,
    };
