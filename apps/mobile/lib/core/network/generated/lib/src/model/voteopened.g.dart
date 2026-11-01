// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voteopened.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VOTEOPENEDCWProxy {
  VOTEOPENED type(VOTEOPENEDTypeEnum type);

  VOTEOPENED battleId(String battleId);

  VOTEOPENED seq(int seq);

  VOTEOPENED at(DateTime at);

  VOTEOPENED round(int round);

  VOTEOPENED closesAt(DateTime closesAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VOTEOPENED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VOTEOPENED(...).copyWith(id: 12, name: "My name")
  /// ````
  VOTEOPENED call({
    VOTEOPENEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    int round,
    DateTime closesAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVOTEOPENED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVOTEOPENED.copyWith.fieldName(...)`
class _$VOTEOPENEDCWProxyImpl implements _$VOTEOPENEDCWProxy {
  const _$VOTEOPENEDCWProxyImpl(this._value);

  final VOTEOPENED _value;

  @override
  VOTEOPENED type(VOTEOPENEDTypeEnum type) => this(type: type);

  @override
  VOTEOPENED battleId(String battleId) => this(battleId: battleId);

  @override
  VOTEOPENED seq(int seq) => this(seq: seq);

  @override
  VOTEOPENED at(DateTime at) => this(at: at);

  @override
  VOTEOPENED round(int round) => this(round: round);

  @override
  VOTEOPENED closesAt(DateTime closesAt) => this(closesAt: closesAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VOTEOPENED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VOTEOPENED(...).copyWith(id: 12, name: "My name")
  /// ````
  VOTEOPENED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
    Object? closesAt = const $CopyWithPlaceholder(),
  }) {
    return VOTEOPENED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as VOTEOPENEDTypeEnum,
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
      round: round == const $CopyWithPlaceholder()
          ? _value.round
          // ignore: cast_nullable_to_non_nullable
          : round as int,
      closesAt: closesAt == const $CopyWithPlaceholder()
          ? _value.closesAt
          // ignore: cast_nullable_to_non_nullable
          : closesAt as DateTime,
    );
  }
}

extension $VOTEOPENEDCopyWith on VOTEOPENED {
  /// Returns a callable class that can be used as follows: `instanceOfVOTEOPENED.copyWith(...)` or like so:`instanceOfVOTEOPENED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VOTEOPENEDCWProxy get copyWith => _$VOTEOPENEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VOTEOPENED _$VOTEOPENEDFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VOTEOPENED', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'battleId', 'seq', 'at', 'round', 'closesAt'],
  );
  final val = VOTEOPENED(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$VOTEOPENEDTypeEnumEnumMap, v),
    ),
    battleId: $checkedConvert('battleId', (v) => v as String),
    seq: $checkedConvert('seq', (v) => (v as num).toInt()),
    at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
    round: $checkedConvert('round', (v) => (v as num).toInt()),
    closesAt: $checkedConvert('closesAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$VOTEOPENEDToJson(VOTEOPENED instance) =>
    <String, dynamic>{
      'type': _$VOTEOPENEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'round': instance.round,
      'closesAt': instance.closesAt.toIso8601String(),
    };

const _$VOTEOPENEDTypeEnumEnumMap = {
  VOTEOPENEDTypeEnum.VOTE_OPENED: 'VOTE_OPENED',
};
