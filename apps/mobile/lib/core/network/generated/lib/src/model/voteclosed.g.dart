// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voteclosed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VOTECLOSEDCWProxy {
  VOTECLOSED type(VOTECLOSEDTypeEnum type);

  VOTECLOSED battleId(String battleId);

  VOTECLOSED seq(int seq);

  VOTECLOSED at(DateTime at);

  VOTECLOSED round(int round);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VOTECLOSED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VOTECLOSED(...).copyWith(id: 12, name: "My name")
  /// ````
  VOTECLOSED call({
    VOTECLOSEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    int round,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVOTECLOSED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVOTECLOSED.copyWith.fieldName(...)`
class _$VOTECLOSEDCWProxyImpl implements _$VOTECLOSEDCWProxy {
  const _$VOTECLOSEDCWProxyImpl(this._value);

  final VOTECLOSED _value;

  @override
  VOTECLOSED type(VOTECLOSEDTypeEnum type) => this(type: type);

  @override
  VOTECLOSED battleId(String battleId) => this(battleId: battleId);

  @override
  VOTECLOSED seq(int seq) => this(seq: seq);

  @override
  VOTECLOSED at(DateTime at) => this(at: at);

  @override
  VOTECLOSED round(int round) => this(round: round);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VOTECLOSED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VOTECLOSED(...).copyWith(id: 12, name: "My name")
  /// ````
  VOTECLOSED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
  }) {
    return VOTECLOSED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as VOTECLOSEDTypeEnum,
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
    );
  }
}

extension $VOTECLOSEDCopyWith on VOTECLOSED {
  /// Returns a callable class that can be used as follows: `instanceOfVOTECLOSED.copyWith(...)` or like so:`instanceOfVOTECLOSED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VOTECLOSEDCWProxy get copyWith => _$VOTECLOSEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VOTECLOSED _$VOTECLOSEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VOTECLOSED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'round'],
      );
      final val = VOTECLOSED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$VOTECLOSEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        round: $checkedConvert('round', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$VOTECLOSEDToJson(VOTECLOSED instance) =>
    <String, dynamic>{
      'type': _$VOTECLOSEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'round': instance.round,
    };

const _$VOTECLOSEDTypeEnumEnumMap = {
  VOTECLOSEDTypeEnum.VOTE_CLOSED: 'VOTE_CLOSED',
};
