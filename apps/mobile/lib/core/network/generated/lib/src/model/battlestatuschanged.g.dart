// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battlestatuschanged.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BATTLESTATUSCHANGEDCWProxy {
  BATTLESTATUSCHANGED type(BATTLESTATUSCHANGEDTypeEnum type);

  BATTLESTATUSCHANGED battleId(String battleId);

  BATTLESTATUSCHANGED seq(int seq);

  BATTLESTATUSCHANGED at(DateTime at);

  BATTLESTATUSCHANGED status(BATTLESTATUSCHANGEDStatusEnum status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BATTLESTATUSCHANGED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BATTLESTATUSCHANGED(...).copyWith(id: 12, name: "My name")
  /// ````
  BATTLESTATUSCHANGED call({
    BATTLESTATUSCHANGEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    BATTLESTATUSCHANGEDStatusEnum status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBATTLESTATUSCHANGED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBATTLESTATUSCHANGED.copyWith.fieldName(...)`
class _$BATTLESTATUSCHANGEDCWProxyImpl implements _$BATTLESTATUSCHANGEDCWProxy {
  const _$BATTLESTATUSCHANGEDCWProxyImpl(this._value);

  final BATTLESTATUSCHANGED _value;

  @override
  BATTLESTATUSCHANGED type(BATTLESTATUSCHANGEDTypeEnum type) =>
      this(type: type);

  @override
  BATTLESTATUSCHANGED battleId(String battleId) => this(battleId: battleId);

  @override
  BATTLESTATUSCHANGED seq(int seq) => this(seq: seq);

  @override
  BATTLESTATUSCHANGED at(DateTime at) => this(at: at);

  @override
  BATTLESTATUSCHANGED status(BATTLESTATUSCHANGEDStatusEnum status) =>
      this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BATTLESTATUSCHANGED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BATTLESTATUSCHANGED(...).copyWith(id: 12, name: "My name")
  /// ````
  BATTLESTATUSCHANGED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return BATTLESTATUSCHANGED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as BATTLESTATUSCHANGEDTypeEnum,
      battleId: battleId == const $CopyWithPlaceholder()
          ? _value.battleId
          // ignore: cast_nullable_to_non_nullable
          : battleId as String,
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as int,
      at: at == const $CopyWithPlaceholder()
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as BATTLESTATUSCHANGEDStatusEnum,
    );
  }
}

extension $BATTLESTATUSCHANGEDCopyWith on BATTLESTATUSCHANGED {
  /// Returns a callable class that can be used as follows: `instanceOfBATTLESTATUSCHANGED.copyWith(...)` or like so:`instanceOfBATTLESTATUSCHANGED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BATTLESTATUSCHANGEDCWProxy get copyWith =>
      _$BATTLESTATUSCHANGEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BATTLESTATUSCHANGED _$BATTLESTATUSCHANGEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BATTLESTATUSCHANGED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'status'],
      );
      final val = BATTLESTATUSCHANGED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$BATTLESTATUSCHANGEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$BATTLESTATUSCHANGEDStatusEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BATTLESTATUSCHANGEDToJson(
  BATTLESTATUSCHANGED instance,
) => <String, dynamic>{
  'type': _$BATTLESTATUSCHANGEDTypeEnumEnumMap[instance.type]!,
  'battleId': instance.battleId,
  'seq': instance.seq,
  'at': instance.at.toIso8601String(),
  'status': _$BATTLESTATUSCHANGEDStatusEnumEnumMap[instance.status]!,
};

const _$BATTLESTATUSCHANGEDTypeEnumEnumMap = {
  BATTLESTATUSCHANGEDTypeEnum.BATTLE_STATUS_CHANGED: 'BATTLE_STATUS_CHANGED',
};

const _$BATTLESTATUSCHANGEDStatusEnumEnumMap = {
  BATTLESTATUSCHANGEDStatusEnum.DRAFT: 'DRAFT',
  BATTLESTATUSCHANGEDStatusEnum.SCHEDULED: 'SCHEDULED',
  BATTLESTATUSCHANGEDStatusEnum.PREPARATION: 'PREPARATION',
  BATTLESTATUSCHANGEDStatusEnum.LIVE: 'LIVE',
  BATTLESTATUSCHANGEDStatusEnum.ENDED: 'ENDED',
  BATTLESTATUSCHANGEDStatusEnum.ARCHIVED: 'ARCHIVED',
  BATTLESTATUSCHANGEDStatusEnum.POSTPONED: 'POSTPONED',
  BATTLESTATUSCHANGEDStatusEnum.CANCELLED: 'CANCELLED',
  BATTLESTATUSCHANGEDStatusEnum.INTERRUPTED: 'INTERRUPTED',
  BATTLESTATUSCHANGEDStatusEnum.SUSPENDED: 'SUSPENDED',
};
