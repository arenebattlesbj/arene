// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sponsor_campaign_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SponsorCampaignResponseCWProxy {
  SponsorCampaignResponse id(String id);

  SponsorCampaignResponse brandName(String brandName);

  SponsorCampaignResponse duelId(String duelId);

  SponsorCampaignResponse startsAt(DateTime startsAt);

  SponsorCampaignResponse endsAt(DateTime endsAt);

  SponsorCampaignResponse status(SponsorCampaignResponseStatusEnum status);

  SponsorCampaignResponse createdAt(DateTime createdAt);

  SponsorCampaignResponse updatedAt(DateTime updatedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SponsorCampaignResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SponsorCampaignResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SponsorCampaignResponse call({
    String id,
    String brandName,
    String duelId,
    DateTime startsAt,
    DateTime endsAt,
    SponsorCampaignResponseStatusEnum status,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSponsorCampaignResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSponsorCampaignResponse.copyWith.fieldName(...)`
class _$SponsorCampaignResponseCWProxyImpl
    implements _$SponsorCampaignResponseCWProxy {
  const _$SponsorCampaignResponseCWProxyImpl(this._value);

  final SponsorCampaignResponse _value;

  @override
  SponsorCampaignResponse id(String id) => this(id: id);

  @override
  SponsorCampaignResponse brandName(String brandName) =>
      this(brandName: brandName);

  @override
  SponsorCampaignResponse duelId(String duelId) => this(duelId: duelId);

  @override
  SponsorCampaignResponse startsAt(DateTime startsAt) =>
      this(startsAt: startsAt);

  @override
  SponsorCampaignResponse endsAt(DateTime endsAt) => this(endsAt: endsAt);

  @override
  SponsorCampaignResponse status(SponsorCampaignResponseStatusEnum status) =>
      this(status: status);

  @override
  SponsorCampaignResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  SponsorCampaignResponse updatedAt(DateTime updatedAt) =>
      this(updatedAt: updatedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SponsorCampaignResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SponsorCampaignResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SponsorCampaignResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? brandName = const $CopyWithPlaceholder(),
    Object? duelId = const $CopyWithPlaceholder(),
    Object? startsAt = const $CopyWithPlaceholder(),
    Object? endsAt = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? updatedAt = const $CopyWithPlaceholder(),
  }) {
    return SponsorCampaignResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      brandName: brandName == const $CopyWithPlaceholder()
          ? _value.brandName
          // ignore: cast_nullable_to_non_nullable
          : brandName as String,
      duelId: duelId == const $CopyWithPlaceholder()
          ? _value.duelId
          // ignore: cast_nullable_to_non_nullable
          : duelId as String,
      startsAt: startsAt == const $CopyWithPlaceholder()
          ? _value.startsAt
          // ignore: cast_nullable_to_non_nullable
          : startsAt as DateTime,
      endsAt: endsAt == const $CopyWithPlaceholder()
          ? _value.endsAt
          // ignore: cast_nullable_to_non_nullable
          : endsAt as DateTime,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SponsorCampaignResponseStatusEnum,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      updatedAt: updatedAt == const $CopyWithPlaceholder()
          ? _value.updatedAt
          // ignore: cast_nullable_to_non_nullable
          : updatedAt as DateTime,
    );
  }
}

extension $SponsorCampaignResponseCopyWith on SponsorCampaignResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSponsorCampaignResponse.copyWith(...)` or like so:`instanceOfSponsorCampaignResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SponsorCampaignResponseCWProxy get copyWith =>
      _$SponsorCampaignResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SponsorCampaignResponse _$SponsorCampaignResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SponsorCampaignResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'brandName',
      'duelId',
      'startsAt',
      'endsAt',
      'status',
      'createdAt',
      'updatedAt',
    ],
  );
  final val = SponsorCampaignResponse(
    id: $checkedConvert('id', (v) => v as String),
    brandName: $checkedConvert('brandName', (v) => v as String),
    duelId: $checkedConvert('duelId', (v) => v as String),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$SponsorCampaignResponseStatusEnumEnumMap, v),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$SponsorCampaignResponseToJson(
  SponsorCampaignResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'brandName': instance.brandName,
  'duelId': instance.duelId,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'status': _$SponsorCampaignResponseStatusEnumEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$SponsorCampaignResponseStatusEnumEnumMap = {
  SponsorCampaignResponseStatusEnum.planned: 'planned',
  SponsorCampaignResponseStatusEnum.active: 'active',
  SponsorCampaignResponseStatusEnum.paused: 'paused',
  SponsorCampaignResponseStatusEnum.ended: 'ended',
};
