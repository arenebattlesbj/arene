// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'streamcut.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$STREAMCUTCWProxy {
  STREAMCUT type(STREAMCUTTypeEnum type);

  STREAMCUT battleId(String battleId);

  STREAMCUT seq(int seq);

  STREAMCUT at(DateTime at);

  STREAMCUT side(STREAMCUTSideEnum side);

  STREAMCUT reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `STREAMCUT(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// STREAMCUT(...).copyWith(id: 12, name: "My name")
  /// ````
  STREAMCUT call({
    STREAMCUTTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    STREAMCUTSideEnum side,
    String reason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSTREAMCUT.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSTREAMCUT.copyWith.fieldName(...)`
class _$STREAMCUTCWProxyImpl implements _$STREAMCUTCWProxy {
  const _$STREAMCUTCWProxyImpl(this._value);

  final STREAMCUT _value;

  @override
  STREAMCUT type(STREAMCUTTypeEnum type) => this(type: type);

  @override
  STREAMCUT battleId(String battleId) => this(battleId: battleId);

  @override
  STREAMCUT seq(int seq) => this(seq: seq);

  @override
  STREAMCUT at(DateTime at) => this(at: at);

  @override
  STREAMCUT side(STREAMCUTSideEnum side) => this(side: side);

  @override
  STREAMCUT reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `STREAMCUT(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// STREAMCUT(...).copyWith(id: 12, name: "My name")
  /// ````
  STREAMCUT call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return STREAMCUT(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as STREAMCUTTypeEnum,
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
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as STREAMCUTSideEnum,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $STREAMCUTCopyWith on STREAMCUT {
  /// Returns a callable class that can be used as follows: `instanceOfSTREAMCUT.copyWith(...)` or like so:`instanceOfSTREAMCUT.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$STREAMCUTCWProxy get copyWith => _$STREAMCUTCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

STREAMCUT _$STREAMCUTFromJson(Map<String, dynamic> json) =>
    $checkedCreate('STREAMCUT', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'side', 'reason'],
      );
      final val = STREAMCUT(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$STREAMCUTTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(_$STREAMCUTSideEnumEnumMap, v),
        ),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$STREAMCUTToJson(STREAMCUT instance) => <String, dynamic>{
  'type': _$STREAMCUTTypeEnumEnumMap[instance.type]!,
  'battleId': instance.battleId,
  'seq': instance.seq,
  'at': instance.at.toIso8601String(),
  'side': _$STREAMCUTSideEnumEnumMap[instance.side]!,
  'reason': instance.reason,
};

const _$STREAMCUTTypeEnumEnumMap = {STREAMCUTTypeEnum.STREAM_CUT: 'STREAM_CUT'};

const _$STREAMCUTSideEnumEnumMap = {
  STREAMCUTSideEnum.A: 'A',
  STREAMCUTSideEnum.B: 'B',
};
