// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challengeselected.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CHALLENGESELECTEDCWProxy {
  CHALLENGESELECTED type(CHALLENGESELECTEDTypeEnum type);

  CHALLENGESELECTED battleId(String battleId);

  CHALLENGESELECTED seq(int seq);

  CHALLENGESELECTED at(DateTime at);

  CHALLENGESELECTED pollId(String pollId);

  CHALLENGESELECTED option(String option);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CHALLENGESELECTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CHALLENGESELECTED(...).copyWith(id: 12, name: "My name")
  /// ````
  CHALLENGESELECTED call({
    CHALLENGESELECTEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    String pollId,
    String option,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCHALLENGESELECTED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCHALLENGESELECTED.copyWith.fieldName(...)`
class _$CHALLENGESELECTEDCWProxyImpl implements _$CHALLENGESELECTEDCWProxy {
  const _$CHALLENGESELECTEDCWProxyImpl(this._value);

  final CHALLENGESELECTED _value;

  @override
  CHALLENGESELECTED type(CHALLENGESELECTEDTypeEnum type) => this(type: type);

  @override
  CHALLENGESELECTED battleId(String battleId) => this(battleId: battleId);

  @override
  CHALLENGESELECTED seq(int seq) => this(seq: seq);

  @override
  CHALLENGESELECTED at(DateTime at) => this(at: at);

  @override
  CHALLENGESELECTED pollId(String pollId) => this(pollId: pollId);

  @override
  CHALLENGESELECTED option(String option) => this(option: option);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CHALLENGESELECTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CHALLENGESELECTED(...).copyWith(id: 12, name: "My name")
  /// ````
  CHALLENGESELECTED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? pollId = const $CopyWithPlaceholder(),
    Object? option = const $CopyWithPlaceholder(),
  }) {
    return CHALLENGESELECTED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CHALLENGESELECTEDTypeEnum,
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
      option: option == const $CopyWithPlaceholder()
          ? _value.option
          // ignore: cast_nullable_to_non_nullable
          : option as String,
    );
  }
}

extension $CHALLENGESELECTEDCopyWith on CHALLENGESELECTED {
  /// Returns a callable class that can be used as follows: `instanceOfCHALLENGESELECTED.copyWith(...)` or like so:`instanceOfCHALLENGESELECTED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CHALLENGESELECTEDCWProxy get copyWith =>
      _$CHALLENGESELECTEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CHALLENGESELECTED _$CHALLENGESELECTEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CHALLENGESELECTED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'pollId',
          'option',
        ],
      );
      final val = CHALLENGESELECTED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$CHALLENGESELECTEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        pollId: $checkedConvert('pollId', (v) => v as String),
        option: $checkedConvert('option', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CHALLENGESELECTEDToJson(CHALLENGESELECTED instance) =>
    <String, dynamic>{
      'type': _$CHALLENGESELECTEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'pollId': instance.pollId,
      'option': instance.option,
    };

const _$CHALLENGESELECTEDTypeEnumEnumMap = {
  CHALLENGESELECTEDTypeEnum.CHALLENGE_SELECTED: 'CHALLENGE_SELECTED',
};
