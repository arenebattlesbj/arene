// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_sponsor_campaign_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateSponsorCampaignDtoCWProxy {
  UpdateSponsorCampaignDto id(String id);

  UpdateSponsorCampaignDto brandName(String? brandName);

  UpdateSponsorCampaignDto startsAt(DateTime? startsAt);

  UpdateSponsorCampaignDto endsAt(DateTime? endsAt);

  UpdateSponsorCampaignDto status(UpdateSponsorCampaignDtoStatusEnum? status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateSponsorCampaignDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateSponsorCampaignDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateSponsorCampaignDto call({
    String id,
    String? brandName,
    DateTime? startsAt,
    DateTime? endsAt,
    UpdateSponsorCampaignDtoStatusEnum? status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateSponsorCampaignDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateSponsorCampaignDto.copyWith.fieldName(...)`
class _$UpdateSponsorCampaignDtoCWProxyImpl
    implements _$UpdateSponsorCampaignDtoCWProxy {
  const _$UpdateSponsorCampaignDtoCWProxyImpl(this._value);

  final UpdateSponsorCampaignDto _value;

  @override
  UpdateSponsorCampaignDto id(String id) => this(id: id);

  @override
  UpdateSponsorCampaignDto brandName(String? brandName) =>
      this(brandName: brandName);

  @override
  UpdateSponsorCampaignDto startsAt(DateTime? startsAt) =>
      this(startsAt: startsAt);

  @override
  UpdateSponsorCampaignDto endsAt(DateTime? endsAt) => this(endsAt: endsAt);

  @override
  UpdateSponsorCampaignDto status(UpdateSponsorCampaignDtoStatusEnum? status) =>
      this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateSponsorCampaignDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateSponsorCampaignDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateSponsorCampaignDto call({
    Object? id = const $CopyWithPlaceholder(),
    Object? brandName = const $CopyWithPlaceholder(),
    Object? startsAt = const $CopyWithPlaceholder(),
    Object? endsAt = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return UpdateSponsorCampaignDto(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      brandName: brandName == const $CopyWithPlaceholder()
          ? _value.brandName
          // ignore: cast_nullable_to_non_nullable
          : brandName as String?,
      startsAt: startsAt == const $CopyWithPlaceholder()
          ? _value.startsAt
          // ignore: cast_nullable_to_non_nullable
          : startsAt as DateTime?,
      endsAt: endsAt == const $CopyWithPlaceholder()
          ? _value.endsAt
          // ignore: cast_nullable_to_non_nullable
          : endsAt as DateTime?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as UpdateSponsorCampaignDtoStatusEnum?,
    );
  }
}

extension $UpdateSponsorCampaignDtoCopyWith on UpdateSponsorCampaignDto {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateSponsorCampaignDto.copyWith(...)` or like so:`instanceOfUpdateSponsorCampaignDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateSponsorCampaignDtoCWProxy get copyWith =>
      _$UpdateSponsorCampaignDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateSponsorCampaignDto _$UpdateSponsorCampaignDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateSponsorCampaignDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id']);
  final val = UpdateSponsorCampaignDto(
    id: $checkedConvert('id', (v) => v as String),
    brandName: $checkedConvert('brandName', (v) => v as String?),
    startsAt: $checkedConvert(
      'startsAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    endsAt: $checkedConvert(
      'endsAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    status: $checkedConvert(
      'status',
      (v) =>
          $enumDecodeNullable(_$UpdateSponsorCampaignDtoStatusEnumEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$UpdateSponsorCampaignDtoToJson(
  UpdateSponsorCampaignDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'brandName': ?instance.brandName,
  'startsAt': ?instance.startsAt?.toIso8601String(),
  'endsAt': ?instance.endsAt?.toIso8601String(),
  'status': ?_$UpdateSponsorCampaignDtoStatusEnumEnumMap[instance.status],
};

const _$UpdateSponsorCampaignDtoStatusEnumEnumMap = {
  UpdateSponsorCampaignDtoStatusEnum.planned: 'planned',
  UpdateSponsorCampaignDtoStatusEnum.active: 'active',
  UpdateSponsorCampaignDtoStatusEnum.paused: 'paused',
  UpdateSponsorCampaignDtoStatusEnum.ended: 'ended',
};
