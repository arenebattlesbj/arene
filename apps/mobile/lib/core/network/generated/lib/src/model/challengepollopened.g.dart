// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challengepollopened.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CHALLENGEPOLLOPENEDCWProxy {
  CHALLENGEPOLLOPENED type(CHALLENGEPOLLOPENEDTypeEnum type);

  CHALLENGEPOLLOPENED battleId(String battleId);

  CHALLENGEPOLLOPENED seq(int seq);

  CHALLENGEPOLLOPENED at(DateTime at);

  CHALLENGEPOLLOPENED pollId(String pollId);

  CHALLENGEPOLLOPENED options(List<String> options);

  CHALLENGEPOLLOPENED closesAt(DateTime closesAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CHALLENGEPOLLOPENED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CHALLENGEPOLLOPENED(...).copyWith(id: 12, name: "My name")
  /// ````
  CHALLENGEPOLLOPENED call({
    CHALLENGEPOLLOPENEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    String pollId,
    List<String> options,
    DateTime closesAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCHALLENGEPOLLOPENED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCHALLENGEPOLLOPENED.copyWith.fieldName(...)`
class _$CHALLENGEPOLLOPENEDCWProxyImpl implements _$CHALLENGEPOLLOPENEDCWProxy {
  const _$CHALLENGEPOLLOPENEDCWProxyImpl(this._value);

  final CHALLENGEPOLLOPENED _value;

  @override
  CHALLENGEPOLLOPENED type(CHALLENGEPOLLOPENEDTypeEnum type) =>
      this(type: type);

  @override
  CHALLENGEPOLLOPENED battleId(String battleId) => this(battleId: battleId);

  @override
  CHALLENGEPOLLOPENED seq(int seq) => this(seq: seq);

  @override
  CHALLENGEPOLLOPENED at(DateTime at) => this(at: at);

  @override
  CHALLENGEPOLLOPENED pollId(String pollId) => this(pollId: pollId);

  @override
  CHALLENGEPOLLOPENED options(List<String> options) => this(options: options);

  @override
  CHALLENGEPOLLOPENED closesAt(DateTime closesAt) => this(closesAt: closesAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CHALLENGEPOLLOPENED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CHALLENGEPOLLOPENED(...).copyWith(id: 12, name: "My name")
  /// ````
  CHALLENGEPOLLOPENED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? pollId = const $CopyWithPlaceholder(),
    Object? options = const $CopyWithPlaceholder(),
    Object? closesAt = const $CopyWithPlaceholder(),
  }) {
    return CHALLENGEPOLLOPENED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CHALLENGEPOLLOPENEDTypeEnum,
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
      pollId: pollId == const $CopyWithPlaceholder()
          ? _value.pollId
          // ignore: cast_nullable_to_non_nullable
          : pollId as String,
      options: options == const $CopyWithPlaceholder()
          ? _value.options
          // ignore: cast_nullable_to_non_nullable
          : options as List<String>,
      closesAt: closesAt == const $CopyWithPlaceholder()
          ? _value.closesAt
          // ignore: cast_nullable_to_non_nullable
          : closesAt as DateTime,
    );
  }
}

extension $CHALLENGEPOLLOPENEDCopyWith on CHALLENGEPOLLOPENED {
  /// Returns a callable class that can be used as follows: `instanceOfCHALLENGEPOLLOPENED.copyWith(...)` or like so:`instanceOfCHALLENGEPOLLOPENED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CHALLENGEPOLLOPENEDCWProxy get copyWith =>
      _$CHALLENGEPOLLOPENEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CHALLENGEPOLLOPENED _$CHALLENGEPOLLOPENEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CHALLENGEPOLLOPENED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'pollId',
          'options',
          'closesAt',
        ],
      );
      final val = CHALLENGEPOLLOPENED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$CHALLENGEPOLLOPENEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        pollId: $checkedConvert('pollId', (v) => v as String),
        options: $checkedConvert(
          'options',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        closesAt: $checkedConvert(
          'closesAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CHALLENGEPOLLOPENEDToJson(
  CHALLENGEPOLLOPENED instance,
) => <String, dynamic>{
  'type': _$CHALLENGEPOLLOPENEDTypeEnumEnumMap[instance.type]!,
  'battleId': instance.battleId,
  'seq': instance.seq,
  'at': instance.at.toIso8601String(),
  'pollId': instance.pollId,
  'options': instance.options,
  'closesAt': instance.closesAt.toIso8601String(),
};

const _$CHALLENGEPOLLOPENEDTypeEnumEnumMap = {
  CHALLENGEPOLLOPENEDTypeEnum.CHALLENGE_POLL_OPENED: 'CHALLENGE_POLL_OPENED',
};
