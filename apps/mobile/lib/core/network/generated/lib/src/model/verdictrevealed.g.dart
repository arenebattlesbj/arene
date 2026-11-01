// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verdictrevealed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VERDICTREVEALEDCWProxy {
  VERDICTREVEALED type(VERDICTREVEALEDTypeEnum type);

  VERDICTREVEALED battleId(String battleId);

  VERDICTREVEALED seq(int seq);

  VERDICTREVEALED at(DateTime at);

  VERDICTREVEALED verdictId(String verdictId);

  VERDICTREVEALED revealedAt(DateTime revealedAt);

  VERDICTREVEALED key(String key);

  VERDICTREVEALED resultJson(String resultJson);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VERDICTREVEALED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VERDICTREVEALED(...).copyWith(id: 12, name: "My name")
  /// ````
  VERDICTREVEALED call({
    VERDICTREVEALEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    String verdictId,
    DateTime revealedAt,
    String key,
    String resultJson,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVERDICTREVEALED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVERDICTREVEALED.copyWith.fieldName(...)`
class _$VERDICTREVEALEDCWProxyImpl implements _$VERDICTREVEALEDCWProxy {
  const _$VERDICTREVEALEDCWProxyImpl(this._value);

  final VERDICTREVEALED _value;

  @override
  VERDICTREVEALED type(VERDICTREVEALEDTypeEnum type) => this(type: type);

  @override
  VERDICTREVEALED battleId(String battleId) => this(battleId: battleId);

  @override
  VERDICTREVEALED seq(int seq) => this(seq: seq);

  @override
  VERDICTREVEALED at(DateTime at) => this(at: at);

  @override
  VERDICTREVEALED verdictId(String verdictId) => this(verdictId: verdictId);

  @override
  VERDICTREVEALED revealedAt(DateTime revealedAt) =>
      this(revealedAt: revealedAt);

  @override
  VERDICTREVEALED key(String key) => this(key: key);

  @override
  VERDICTREVEALED resultJson(String resultJson) => this(resultJson: resultJson);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VERDICTREVEALED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VERDICTREVEALED(...).copyWith(id: 12, name: "My name")
  /// ````
  VERDICTREVEALED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? verdictId = const $CopyWithPlaceholder(),
    Object? revealedAt = const $CopyWithPlaceholder(),
    Object? key = const $CopyWithPlaceholder(),
    Object? resultJson = const $CopyWithPlaceholder(),
  }) {
    return VERDICTREVEALED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as VERDICTREVEALEDTypeEnum,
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
      verdictId: verdictId == const $CopyWithPlaceholder()
          ? _value.verdictId
          // ignore: cast_nullable_to_non_nullable
          : verdictId as String,
      revealedAt: revealedAt == const $CopyWithPlaceholder()
          ? _value.revealedAt
          // ignore: cast_nullable_to_non_nullable
          : revealedAt as DateTime,
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      resultJson: resultJson == const $CopyWithPlaceholder()
          ? _value.resultJson
          // ignore: cast_nullable_to_non_nullable
          : resultJson as String,
    );
  }
}

extension $VERDICTREVEALEDCopyWith on VERDICTREVEALED {
  /// Returns a callable class that can be used as follows: `instanceOfVERDICTREVEALED.copyWith(...)` or like so:`instanceOfVERDICTREVEALED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VERDICTREVEALEDCWProxy get copyWith => _$VERDICTREVEALEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VERDICTREVEALED _$VERDICTREVEALEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VERDICTREVEALED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'verdictId',
          'revealedAt',
          'key',
          'resultJson',
        ],
      );
      final val = VERDICTREVEALED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$VERDICTREVEALEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        verdictId: $checkedConvert('verdictId', (v) => v as String),
        revealedAt: $checkedConvert(
          'revealedAt',
          (v) => DateTime.parse(v as String),
        ),
        key: $checkedConvert('key', (v) => v as String),
        resultJson: $checkedConvert('resultJson', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$VERDICTREVEALEDToJson(VERDICTREVEALED instance) =>
    <String, dynamic>{
      'type': _$VERDICTREVEALEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'verdictId': instance.verdictId,
      'revealedAt': instance.revealedAt.toIso8601String(),
      'key': instance.key,
      'resultJson': instance.resultJson,
    };

const _$VERDICTREVEALEDTypeEnumEnumMap = {
  VERDICTREVEALEDTypeEnum.VERDICT_REVEALED: 'VERDICT_REVEALED',
};
