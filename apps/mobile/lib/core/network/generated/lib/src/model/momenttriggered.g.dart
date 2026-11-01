// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'momenttriggered.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MOMENTTRIGGEREDCWProxy {
  MOMENTTRIGGERED type(MOMENTTRIGGEREDTypeEnum type);

  MOMENTTRIGGERED battleId(String battleId);

  MOMENTTRIGGERED seq(int seq);

  MOMENTTRIGGERED at(DateTime at);

  MOMENTTRIGGERED moment(MOMENTTRIGGEREDMomentEnum moment);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MOMENTTRIGGERED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MOMENTTRIGGERED(...).copyWith(id: 12, name: "My name")
  /// ````
  MOMENTTRIGGERED call({
    MOMENTTRIGGEREDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    MOMENTTRIGGEREDMomentEnum moment,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMOMENTTRIGGERED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMOMENTTRIGGERED.copyWith.fieldName(...)`
class _$MOMENTTRIGGEREDCWProxyImpl implements _$MOMENTTRIGGEREDCWProxy {
  const _$MOMENTTRIGGEREDCWProxyImpl(this._value);

  final MOMENTTRIGGERED _value;

  @override
  MOMENTTRIGGERED type(MOMENTTRIGGEREDTypeEnum type) => this(type: type);

  @override
  MOMENTTRIGGERED battleId(String battleId) => this(battleId: battleId);

  @override
  MOMENTTRIGGERED seq(int seq) => this(seq: seq);

  @override
  MOMENTTRIGGERED at(DateTime at) => this(at: at);

  @override
  MOMENTTRIGGERED moment(MOMENTTRIGGEREDMomentEnum moment) =>
      this(moment: moment);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MOMENTTRIGGERED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MOMENTTRIGGERED(...).copyWith(id: 12, name: "My name")
  /// ````
  MOMENTTRIGGERED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? moment = const $CopyWithPlaceholder(),
  }) {
    return MOMENTTRIGGERED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as MOMENTTRIGGEREDTypeEnum,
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
      moment: moment == const $CopyWithPlaceholder()
          ? _value.moment
          // ignore: cast_nullable_to_non_nullable
          : moment as MOMENTTRIGGEREDMomentEnum,
    );
  }
}

extension $MOMENTTRIGGEREDCopyWith on MOMENTTRIGGERED {
  /// Returns a callable class that can be used as follows: `instanceOfMOMENTTRIGGERED.copyWith(...)` or like so:`instanceOfMOMENTTRIGGERED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MOMENTTRIGGEREDCWProxy get copyWith => _$MOMENTTRIGGEREDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MOMENTTRIGGERED _$MOMENTTRIGGEREDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MOMENTTRIGGERED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'moment'],
      );
      final val = MOMENTTRIGGERED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$MOMENTTRIGGEREDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        moment: $checkedConvert(
          'moment',
          (v) => $enumDecode(_$MOMENTTRIGGEREDMomentEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MOMENTTRIGGEREDToJson(MOMENTTRIGGERED instance) =>
    <String, dynamic>{
      'type': _$MOMENTTRIGGEREDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'moment': _$MOMENTTRIGGEREDMomentEnumEnumMap[instance.moment]!,
    };

const _$MOMENTTRIGGEREDTypeEnumEnumMap = {
  MOMENTTRIGGEREDTypeEnum.MOMENT_TRIGGERED: 'MOMENT_TRIGGERED',
};

const _$MOMENTTRIGGEREDMomentEnumEnumMap = {
  MOMENTTRIGGEREDMomentEnum.CREATORS_ENTRANCE: 'CREATORS_ENTRANCE',
  MOMENTTRIGGEREDMomentEnum.FINAL_COUNTDOWN: 'FINAL_COUNTDOWN',
  MOMENTTRIGGEREDMomentEnum.TRUTH: 'TRUTH',
};
