// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_play_recharge_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GooglePlayRechargeResponseCWProxy {
  GooglePlayRechargeResponse transaction(WalletLedgerEntryResponse transaction);

  GooglePlayRechargeResponse replay(bool replay);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GooglePlayRechargeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GooglePlayRechargeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GooglePlayRechargeResponse call({
    WalletLedgerEntryResponse transaction,
    bool replay,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGooglePlayRechargeResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGooglePlayRechargeResponse.copyWith.fieldName(...)`
class _$GooglePlayRechargeResponseCWProxyImpl
    implements _$GooglePlayRechargeResponseCWProxy {
  const _$GooglePlayRechargeResponseCWProxyImpl(this._value);

  final GooglePlayRechargeResponse _value;

  @override
  GooglePlayRechargeResponse transaction(
    WalletLedgerEntryResponse transaction,
  ) => this(transaction: transaction);

  @override
  GooglePlayRechargeResponse replay(bool replay) => this(replay: replay);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GooglePlayRechargeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GooglePlayRechargeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GooglePlayRechargeResponse call({
    Object? transaction = const $CopyWithPlaceholder(),
    Object? replay = const $CopyWithPlaceholder(),
  }) {
    return GooglePlayRechargeResponse(
      transaction: transaction == const $CopyWithPlaceholder()
          ? _value.transaction
          // ignore: cast_nullable_to_non_nullable
          : transaction as WalletLedgerEntryResponse,
      replay: replay == const $CopyWithPlaceholder()
          ? _value.replay
          // ignore: cast_nullable_to_non_nullable
          : replay as bool,
    );
  }
}

extension $GooglePlayRechargeResponseCopyWith on GooglePlayRechargeResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGooglePlayRechargeResponse.copyWith(...)` or like so:`instanceOfGooglePlayRechargeResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GooglePlayRechargeResponseCWProxy get copyWith =>
      _$GooglePlayRechargeResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GooglePlayRechargeResponse _$GooglePlayRechargeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GooglePlayRechargeResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['transaction', 'replay']);
  final val = GooglePlayRechargeResponse(
    transaction: $checkedConvert(
      'transaction',
      (v) => WalletLedgerEntryResponse.fromJson(v as Map<String, dynamic>),
    ),
    replay: $checkedConvert('replay', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$GooglePlayRechargeResponseToJson(
  GooglePlayRechargeResponse instance,
) => <String, dynamic>{
  'transaction': instance.transaction.toJson(),
  'replay': instance.replay,
};
