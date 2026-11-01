// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roundreplayed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ROUNDREPLAYEDCWProxy {
  ROUNDREPLAYED type(ROUNDREPLAYEDTypeEnum type);

  ROUNDREPLAYED battleId(String battleId);

  ROUNDREPLAYED seq(int seq);

  ROUNDREPLAYED at(DateTime at);

  ROUNDREPLAYED round(int round);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDREPLAYED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDREPLAYED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDREPLAYED call({
    ROUNDREPLAYEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    int round,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfROUNDREPLAYED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfROUNDREPLAYED.copyWith.fieldName(...)`
class _$ROUNDREPLAYEDCWProxyImpl implements _$ROUNDREPLAYEDCWProxy {
  const _$ROUNDREPLAYEDCWProxyImpl(this._value);

  final ROUNDREPLAYED _value;

  @override
  ROUNDREPLAYED type(ROUNDREPLAYEDTypeEnum type) => this(type: type);

  @override
  ROUNDREPLAYED battleId(String battleId) => this(battleId: battleId);

  @override
  ROUNDREPLAYED seq(int seq) => this(seq: seq);

  @override
  ROUNDREPLAYED at(DateTime at) => this(at: at);

  @override
  ROUNDREPLAYED round(int round) => this(round: round);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ROUNDREPLAYED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ROUNDREPLAYED(...).copyWith(id: 12, name: "My name")
  /// ````
  ROUNDREPLAYED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
  }) {
    return ROUNDREPLAYED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ROUNDREPLAYEDTypeEnum,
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

extension $ROUNDREPLAYEDCopyWith on ROUNDREPLAYED {
  /// Returns a callable class that can be used as follows: `instanceOfROUNDREPLAYED.copyWith(...)` or like so:`instanceOfROUNDREPLAYED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ROUNDREPLAYEDCWProxy get copyWith => _$ROUNDREPLAYEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ROUNDREPLAYED _$ROUNDREPLAYEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ROUNDREPLAYED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'round'],
      );
      final val = ROUNDREPLAYED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ROUNDREPLAYEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        round: $checkedConvert('round', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ROUNDREPLAYEDToJson(ROUNDREPLAYED instance) =>
    <String, dynamic>{
      'type': _$ROUNDREPLAYEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'round': instance.round,
    };

const _$ROUNDREPLAYEDTypeEnumEnumMap = {
  ROUNDREPLAYEDTypeEnum.ROUND_REPLAYED: 'ROUND_REPLAYED',
};
