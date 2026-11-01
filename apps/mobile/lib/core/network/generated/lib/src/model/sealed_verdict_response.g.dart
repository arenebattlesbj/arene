// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sealed_verdict_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SealedVerdictResponseCWProxy {
  SealedVerdictResponse id(String id);

  SealedVerdictResponse sourceType(
    SealedVerdictResponseSourceTypeEnum sourceType,
  );

  SealedVerdictResponse sourceId(String sourceId);

  SealedVerdictResponse status(SealedVerdictResponseStatusEnum status);

  SealedVerdictResponse revealAt(String revealAt);

  SealedVerdictResponse sealed_(SealedPayloadResponse sealed_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SealedVerdictResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SealedVerdictResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SealedVerdictResponse call({
    String id,
    SealedVerdictResponseSourceTypeEnum sourceType,
    String sourceId,
    SealedVerdictResponseStatusEnum status,
    String revealAt,
    SealedPayloadResponse sealed_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSealedVerdictResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSealedVerdictResponse.copyWith.fieldName(...)`
class _$SealedVerdictResponseCWProxyImpl
    implements _$SealedVerdictResponseCWProxy {
  const _$SealedVerdictResponseCWProxyImpl(this._value);

  final SealedVerdictResponse _value;

  @override
  SealedVerdictResponse id(String id) => this(id: id);

  @override
  SealedVerdictResponse sourceType(
    SealedVerdictResponseSourceTypeEnum sourceType,
  ) => this(sourceType: sourceType);

  @override
  SealedVerdictResponse sourceId(String sourceId) => this(sourceId: sourceId);

  @override
  SealedVerdictResponse status(SealedVerdictResponseStatusEnum status) =>
      this(status: status);

  @override
  SealedVerdictResponse revealAt(String revealAt) => this(revealAt: revealAt);

  @override
  SealedVerdictResponse sealed_(SealedPayloadResponse sealed_) =>
      this(sealed_: sealed_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SealedVerdictResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SealedVerdictResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SealedVerdictResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? sourceType = const $CopyWithPlaceholder(),
    Object? sourceId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? revealAt = const $CopyWithPlaceholder(),
    Object? sealed_ = const $CopyWithPlaceholder(),
  }) {
    return SealedVerdictResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      sourceType: sourceType == const $CopyWithPlaceholder()
          ? _value.sourceType
          // ignore: cast_nullable_to_non_nullable
          : sourceType as SealedVerdictResponseSourceTypeEnum,
      sourceId: sourceId == const $CopyWithPlaceholder()
          ? _value.sourceId
          // ignore: cast_nullable_to_non_nullable
          : sourceId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SealedVerdictResponseStatusEnum,
      revealAt: revealAt == const $CopyWithPlaceholder()
          ? _value.revealAt
          // ignore: cast_nullable_to_non_nullable
          : revealAt as String,
      sealed_: sealed_ == const $CopyWithPlaceholder()
          ? _value.sealed_
          // ignore: cast_nullable_to_non_nullable
          : sealed_ as SealedPayloadResponse,
    );
  }
}

extension $SealedVerdictResponseCopyWith on SealedVerdictResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSealedVerdictResponse.copyWith(...)` or like so:`instanceOfSealedVerdictResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SealedVerdictResponseCWProxy get copyWith =>
      _$SealedVerdictResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SealedVerdictResponse _$SealedVerdictResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SealedVerdictResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'sourceType',
      'sourceId',
      'status',
      'revealAt',
      'sealed',
    ],
  );
  final val = SealedVerdictResponse(
    id: $checkedConvert('id', (v) => v as String),
    sourceType: $checkedConvert(
      'sourceType',
      (v) => $enumDecode(_$SealedVerdictResponseSourceTypeEnumEnumMap, v),
    ),
    sourceId: $checkedConvert('sourceId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$SealedVerdictResponseStatusEnumEnumMap, v),
    ),
    revealAt: $checkedConvert('revealAt', (v) => v as String),
    sealed_: $checkedConvert(
      'sealed',
      (v) => SealedPayloadResponse.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
}, fieldKeyMap: const {'sealed_': 'sealed'});

Map<String, dynamic> _$SealedVerdictResponseToJson(
  SealedVerdictResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'sourceType':
      _$SealedVerdictResponseSourceTypeEnumEnumMap[instance.sourceType]!,
  'sourceId': instance.sourceId,
  'status': _$SealedVerdictResponseStatusEnumEnumMap[instance.status]!,
  'revealAt': instance.revealAt,
  'sealed': instance.sealed_.toJson(),
};

const _$SealedVerdictResponseSourceTypeEnumEnumMap = {
  SealedVerdictResponseSourceTypeEnum.duel: 'duel',
  SealedVerdictResponseSourceTypeEnum.battle: 'battle',
};

const _$SealedVerdictResponseStatusEnumEnumMap = {
  SealedVerdictResponseStatusEnum.sealed_: 'sealed',
};
