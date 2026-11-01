// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verdictsealed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VERDICTSEALEDCWProxy {
  VERDICTSEALED type(VERDICTSEALEDTypeEnum type);

  VERDICTSEALED battleId(String battleId);

  VERDICTSEALED seq(int seq);

  VERDICTSEALED at(DateTime at);

  VERDICTSEALED verdictId(String verdictId);

  VERDICTSEALED revealAt(DateTime revealAt);

  VERDICTSEALED nonce(String nonce);

  VERDICTSEALED ciphertext(String ciphertext);

  VERDICTSEALED authTag(String authTag);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VERDICTSEALED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VERDICTSEALED(...).copyWith(id: 12, name: "My name")
  /// ````
  VERDICTSEALED call({
    VERDICTSEALEDTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    String verdictId,
    DateTime revealAt,
    String nonce,
    String ciphertext,
    String authTag,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVERDICTSEALED.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVERDICTSEALED.copyWith.fieldName(...)`
class _$VERDICTSEALEDCWProxyImpl implements _$VERDICTSEALEDCWProxy {
  const _$VERDICTSEALEDCWProxyImpl(this._value);

  final VERDICTSEALED _value;

  @override
  VERDICTSEALED type(VERDICTSEALEDTypeEnum type) => this(type: type);

  @override
  VERDICTSEALED battleId(String battleId) => this(battleId: battleId);

  @override
  VERDICTSEALED seq(int seq) => this(seq: seq);

  @override
  VERDICTSEALED at(DateTime at) => this(at: at);

  @override
  VERDICTSEALED verdictId(String verdictId) => this(verdictId: verdictId);

  @override
  VERDICTSEALED revealAt(DateTime revealAt) => this(revealAt: revealAt);

  @override
  VERDICTSEALED nonce(String nonce) => this(nonce: nonce);

  @override
  VERDICTSEALED ciphertext(String ciphertext) => this(ciphertext: ciphertext);

  @override
  VERDICTSEALED authTag(String authTag) => this(authTag: authTag);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VERDICTSEALED(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VERDICTSEALED(...).copyWith(id: 12, name: "My name")
  /// ````
  VERDICTSEALED call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? verdictId = const $CopyWithPlaceholder(),
    Object? revealAt = const $CopyWithPlaceholder(),
    Object? nonce = const $CopyWithPlaceholder(),
    Object? ciphertext = const $CopyWithPlaceholder(),
    Object? authTag = const $CopyWithPlaceholder(),
  }) {
    return VERDICTSEALED(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as VERDICTSEALEDTypeEnum,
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
      revealAt: revealAt == const $CopyWithPlaceholder()
          ? _value.revealAt
          // ignore: cast_nullable_to_non_nullable
          : revealAt as DateTime,
      nonce: nonce == const $CopyWithPlaceholder()
          ? _value.nonce
          // ignore: cast_nullable_to_non_nullable
          : nonce as String,
      ciphertext: ciphertext == const $CopyWithPlaceholder()
          ? _value.ciphertext
          // ignore: cast_nullable_to_non_nullable
          : ciphertext as String,
      authTag: authTag == const $CopyWithPlaceholder()
          ? _value.authTag
          // ignore: cast_nullable_to_non_nullable
          : authTag as String,
    );
  }
}

extension $VERDICTSEALEDCopyWith on VERDICTSEALED {
  /// Returns a callable class that can be used as follows: `instanceOfVERDICTSEALED.copyWith(...)` or like so:`instanceOfVERDICTSEALED.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VERDICTSEALEDCWProxy get copyWith => _$VERDICTSEALEDCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VERDICTSEALED _$VERDICTSEALEDFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VERDICTSEALED', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'type',
          'battleId',
          'seq',
          'at',
          'verdictId',
          'revealAt',
          'nonce',
          'ciphertext',
          'authTag',
        ],
      );
      final val = VERDICTSEALED(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$VERDICTSEALEDTypeEnumEnumMap, v),
        ),
        battleId: $checkedConvert('battleId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        verdictId: $checkedConvert('verdictId', (v) => v as String),
        revealAt: $checkedConvert(
          'revealAt',
          (v) => DateTime.parse(v as String),
        ),
        nonce: $checkedConvert('nonce', (v) => v as String),
        ciphertext: $checkedConvert('ciphertext', (v) => v as String),
        authTag: $checkedConvert('authTag', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$VERDICTSEALEDToJson(VERDICTSEALED instance) =>
    <String, dynamic>{
      'type': _$VERDICTSEALEDTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'verdictId': instance.verdictId,
      'revealAt': instance.revealAt.toIso8601String(),
      'nonce': instance.nonce,
      'ciphertext': instance.ciphertext,
      'authTag': instance.authTag,
    };

const _$VERDICTSEALEDTypeEnumEnumMap = {
  VERDICTSEALEDTypeEnum.VERDICT_SEALED: 'VERDICT_SEALED',
};
