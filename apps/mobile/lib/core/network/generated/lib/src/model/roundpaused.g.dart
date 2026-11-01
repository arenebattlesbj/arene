// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roundpaused.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ROUNDPAUSEDCWProxy {
  ROUNDPAUSED type(ROUNDPAUSEDTypeEnum type);

  ROUNDPAUSED battleId(String battleId);

  ROUNDPAUSED seq(int seq);

  ROUNDPAUSED at(DateTime at);

  ROUNDPAUSED round(int round);

  ROUNDPAUSED reason(String reason);

  ROUNDPAUSED resumeBy(DateTime resumeBy);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDPAUSED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDPAUSED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDPAUSED call({
    ROUNDPAUSEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    int round,
    String reason,
    DateTime resumeBy,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfROUNDPAUSED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfROUNDPAUSED.copyWith.fieldName(...)`
class _$ROUNDPAUSEDCWProxyImpl implements _$ROUNDPAUSEDCWProxy {
  const _$ROUNDPAUSEDCWProxyImpl(this._value);

  final ROUNDPAUSED _value;

  @override
  ROUNDPAUSED type(ROUNDPAUSEDTypeEnum type) => this(type: type);

  @override
  ROUNDPAUSED battleId(String battleId) => this(battleId: battleId);

  @override
  ROUNDPAUSED seq(int seq) => this(seq: seq);

  @override
  ROUNDPAUSED at(DateTime at) => this(at: at);

  @override
  ROUNDPAUSED round(int round) => this(round: round);

  @override
  ROUNDPAUSED reason(String reason) => this(reason: reason);

  @override
  ROUNDPAUSED resumeBy(DateTime resumeBy) => this(resumeBy: resumeBy);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDPAUSED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDPAUSED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDPAUSED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? resumeBy = const $CopyWithPlaceholder(),
  }) {
    return ROUNDPAUSED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ROUNDPAUSEDTypeEnum,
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
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      resumeBy: resumeBy == const $CopyWithPlaceholder()
          ? _value.resumeBy
          // ignore: cast_nullable_to_non_nullable
          : resumeBy as DateTime,
    );
  }
}

extension $ROUNDPAUSEDCopyWith on ROUNDPAUSED {
  /// Returns a callable class that can be used as follows: `instanceOfROUNDPAUSED.copyWith(...)` or like so:`instanceOfROUNDPAUSED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ROUNDPAUSEDCWProxy get copyWith => _$ROUNDPAUSEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ROUNDPAUSED _$ROUNDPAUSEDFromJson(Map<String, dynamic> json) => $checkedCreate(
  'ROUNDPAUSED',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'type',
        'battleId',
        'seq',
        'at',
        'round',
        'reason',
        'resumeBy',
      ],
    );
    final val = ROUNDPAUSED(
      type: $checkedConvert(
        'type',
        (v) => $enumDecode(_$ROUNDPAUSEDTypeEnumEnumMap, v),
      ),
      battleId: $checkedConvert('battleId', (v) => v as String),
      seq: $checkedConvert('seq', (v) => (v as num).toInt()),
      at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
      round: $checkedConvert('round', (v) => (v as num).toInt()),
      reason: $checkedConvert('reason', (v) => v as String),
      resumeBy: $checkedConvert('resumeBy', (v) => DateTime.parse(v as String)),
    );
    return val;
  },
);

Map<String, dynamic> _$ROUNDPAUSEDToJson(ROUNDPAUSED instance) =>
    <String, dynamic>{
      'type': _$ROUNDPAUSEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'round': instance.round,
      'reason': instance.reason,
      'resumeBy': instance.resumeBy.toIso8601String(),
    };

const _$ROUNDPAUSEDTypeEnumEnumMap = {
  ROUNDPAUSEDTypeEnum.ROUND_PAUSED: 'ROUND_PAUSED',
};
