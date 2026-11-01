// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gageselected.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GAGESELECTEDCWProxy {
  GAGESELECTED type(GAGESELECTEDTypeEnum type);

  GAGESELECTED battleId(String battleId);

  GAGESELECTED seq(int seq);

  GAGESELECTED at(DateTime at);

  GAGESELECTED label(String label);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GAGESELECTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GAGESELECTED(...).copyWith(id: 12, name: "My name")
  /// ````
  GAGESELECTED call({
    GAGESELECTEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    String label,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGAGESELECTED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGAGESELECTED.copyWith.fieldName(...)`
class _$GAGESELECTEDCWProxyImpl implements _$GAGESELECTEDCWProxy {
  const _$GAGESELECTEDCWProxyImpl(this._value);

  final GAGESELECTED _value;

  @override
  GAGESELECTED type(GAGESELECTEDTypeEnum type) => this(type: type);

  @override
  GAGESELECTED battleId(String battleId) => this(battleId: battleId);

  @override
  GAGESELECTED seq(int seq) => this(seq: seq);

  @override
  GAGESELECTED at(DateTime at) => this(at: at);

  @override
  GAGESELECTED label(String label) => this(label: label);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GAGESELECTED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GAGESELECTED(...).copyWith(id: 12, name: "My name")
  /// ````
  GAGESELECTED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
  }) {
    return GAGESELECTED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as GAGESELECTEDTypeEnum,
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
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
    );
  }
}

extension $GAGESELECTEDCopyWith on GAGESELECTED {
  /// Returns a callable class that can be used as follows: `instanceOfGAGESELECTED.copyWith(...)` or like so:`instanceOfGAGESELECTED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GAGESELECTEDCWProxy get copyWith => _$GAGESELECTEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GAGESELECTED _$GAGESELECTEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GAGESELECTED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'battleId', 'seq', 'at', 'label'],
      );
      final val = GAGESELECTED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$GAGESELECTEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        label: $checkedConvert('label', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$GAGESELECTEDToJson(GAGESELECTED instance) =>
    <String, dynamic>{
      'type': _$GAGESELECTEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'label': instance.label,
    };

const _$GAGESELECTEDTypeEnumEnumMap = {
  GAGESELECTEDTypeEnum.GAGE_SELECTED: 'GAGE_SELECTED',
};
