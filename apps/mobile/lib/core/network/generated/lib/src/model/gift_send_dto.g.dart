// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_send_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftSendDtoCWProxy {
  GiftSendDto giftId(String giftId);

  GiftSendDto side(GiftSendDtoSideEnum side);

  GiftSendDto idempotencyKey(String idempotencyKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftSendDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftSendDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftSendDto call({
    String giftId,
    GiftSendDtoSideEnum side,
    String idempotencyKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGiftSendDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGiftSendDto.copyWith.fieldName(...)`
class _$GiftSendDtoCWProxyImpl implements _$GiftSendDtoCWProxy {
  const _$GiftSendDtoCWProxyImpl(this._value);

  final GiftSendDto _value;

  @override
  GiftSendDto giftId(String giftId) => this(giftId: giftId);

  @override
  GiftSendDto side(GiftSendDtoSideEnum side) => this(side: side);

  @override
  GiftSendDto idempotencyKey(String idempotencyKey) =>
      this(idempotencyKey: idempotencyKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GiftSendDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GiftSendDto(...).copyWith(id: 12, name: "My name")
  /// ````
  GiftSendDto call({
    Object? giftId = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? idempotencyKey = const $CopyWithPlaceholder(),
  }) {
    return GiftSendDto(
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as String,
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as GiftSendDtoSideEnum,
      idempotencyKey: idempotencyKey == const $CopyWithPlaceholder()
          ? _value.idempotencyKey
          // ignore: cast_nullable_to_non_nullable
          : idempotencyKey as String,
    );
  }
}

extension $GiftSendDtoCopyWith on GiftSendDto {
  /// Returns a callable class that can be used as follows: `instanceOfGiftSendDto.copyWith(...)` or like so:`instanceOfGiftSendDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftSendDtoCWProxy get copyWith => _$GiftSendDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftSendDto _$GiftSendDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'GiftSendDto',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['giftId', 'side', 'idempotencyKey']);
    final val = GiftSendDto(
      giftId: $checkedConvert('giftId', (v) => v as String),
      side: $checkedConvert(
        'side',
        (v) => $enumDecode(_$GiftSendDtoSideEnumEnumMap, v),
      ),
      idempotencyKey: $checkedConvert('idempotencyKey', (v) => v as String),
    );
    return val;
  },
);

Map<String, dynamic> _$GiftSendDtoToJson(GiftSendDto instance) =>
    <String, dynamic>{
      'giftId': instance.giftId,
      'side': _$GiftSendDtoSideEnumEnumMap[instance.side]!,
      'idempotencyKey': instance.idempotencyKey,
    };

const _$GiftSendDtoSideEnumEnumMap = {
  GiftSendDtoSideEnum.A: 'A',
  GiftSendDtoSideEnum.B: 'B',
};
