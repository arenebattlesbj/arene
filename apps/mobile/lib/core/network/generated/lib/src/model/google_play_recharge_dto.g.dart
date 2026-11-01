// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_play_recharge_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GooglePlayRechargeDtoCWProxy {
  GooglePlayRechargeDto packId(String packId);

  GooglePlayRechargeDto idempotencyKey(String idempotencyKey);

  GooglePlayRechargeDto purchaseToken(String purchaseToken);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GooglePlayRechargeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GooglePlayRechargeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GooglePlayRechargeDto call({
    String packId,
    String idempotencyKey,
    String purchaseToken,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGooglePlayRechargeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGooglePlayRechargeDto.copyWith.fieldName(...)`
class _$GooglePlayRechargeDtoCWProxyImpl
    implements _$GooglePlayRechargeDtoCWProxy {
  const _$GooglePlayRechargeDtoCWProxyImpl(this._value);

  final GooglePlayRechargeDto _value;

  @override
  GooglePlayRechargeDto packId(String packId) => this(packId: packId);

  @override
  GooglePlayRechargeDto idempotencyKey(String idempotencyKey) =>
      this(idempotencyKey: idempotencyKey);

  @override
  GooglePlayRechargeDto purchaseToken(String purchaseToken) =>
      this(purchaseToken: purchaseToken);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GooglePlayRechargeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GooglePlayRechargeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GooglePlayRechargeDto call({
    Object? packId = const $CopyWithPlaceholder(),
    Object? idempotencyKey = const $CopyWithPlaceholder(),
    Object? purchaseToken = const $CopyWithPlaceholder(),
  }) {
    return GooglePlayRechargeDto(
      packId: packId == const $CopyWithPlaceholder()
          ? _value.packId
          // ignore: cast_nullable_to_non_nullable
          : packId as String,
      idempotencyKey: idempotencyKey == const $CopyWithPlaceholder()
          ? _value.idempotencyKey
          // ignore: cast_nullable_to_non_nullable
          : idempotencyKey as String,
      purchaseToken: purchaseToken == const $CopyWithPlaceholder()
          ? _value.purchaseToken
          // ignore: cast_nullable_to_non_nullable
          : purchaseToken as String,
    );
  }
}

extension $GooglePlayRechargeDtoCopyWith on GooglePlayRechargeDto {
  /// Returns a callable class that can be used as follows: `instanceOfGooglePlayRechargeDto.copyWith(...)` or like so:`instanceOfGooglePlayRechargeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GooglePlayRechargeDtoCWProxy get copyWith =>
      _$GooglePlayRechargeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GooglePlayRechargeDto _$GooglePlayRechargeDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GooglePlayRechargeDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['packId', 'idempotencyKey', 'purchaseToken'],
  );
  final val = GooglePlayRechargeDto(
    packId: $checkedConvert('packId', (v) => v as String),
    idempotencyKey: $checkedConvert('idempotencyKey', (v) => v as String),
    purchaseToken: $checkedConvert('purchaseToken', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$GooglePlayRechargeDtoToJson(
  GooglePlayRechargeDto instance,
) => <String, dynamic>{
  'packId': instance.packId,
  'idempotencyKey': instance.idempotencyKey,
  'purchaseToken': instance.purchaseToken,
};
