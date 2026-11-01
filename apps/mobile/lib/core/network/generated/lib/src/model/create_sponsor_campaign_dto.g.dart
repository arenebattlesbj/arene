// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_sponsor_campaign_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateSponsorCampaignDtoCWProxy {
  CreateSponsorCampaignDto brandName(String brandName);

  CreateSponsorCampaignDto duelId(String duelId);

  CreateSponsorCampaignDto startsAt(DateTime startsAt);

  CreateSponsorCampaignDto endsAt(DateTime endsAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateSponsorCampaignDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateSponsorCampaignDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateSponsorCampaignDto call({
    String brandName,
    String duelId,
    DateTime startsAt,
    DateTime endsAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateSponsorCampaignDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateSponsorCampaignDto.copyWith.fieldName(...)`
class _$CreateSponsorCampaignDtoCWProxyImpl
    implements _$CreateSponsorCampaignDtoCWProxy {
  const _$CreateSponsorCampaignDtoCWProxyImpl(this._value);

  final CreateSponsorCampaignDto _value;

  @override
  CreateSponsorCampaignDto brandName(String brandName) =>
      this(brandName: brandName);

  @override
  CreateSponsorCampaignDto duelId(String duelId) => this(duelId: duelId);

  @override
  CreateSponsorCampaignDto startsAt(DateTime startsAt) =>
      this(startsAt: startsAt);

  @override
  CreateSponsorCampaignDto endsAt(DateTime endsAt) => this(endsAt: endsAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateSponsorCampaignDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateSponsorCampaignDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateSponsorCampaignDto call({
    Object? brandName = const $CopyWithPlaceholder(),
    Object? duelId = const $CopyWithPlaceholder(),
    Object? startsAt = const $CopyWithPlaceholder(),
    Object? endsAt = const $CopyWithPlaceholder(),
  }) {
    return CreateSponsorCampaignDto(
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
    );
  }
}

extension $CreateSponsorCampaignDtoCopyWith on CreateSponsorCampaignDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateSponsorCampaignDto.copyWith(...)` or like so:`instanceOfCreateSponsorCampaignDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateSponsorCampaignDtoCWProxy get copyWith =>
      _$CreateSponsorCampaignDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateSponsorCampaignDto _$CreateSponsorCampaignDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateSponsorCampaignDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['brandName', 'duelId', 'startsAt', 'endsAt'],
  );
  final val = CreateSponsorCampaignDto(
    brandName: $checkedConvert('brandName', (v) => v as String),
    duelId: $checkedConvert('duelId', (v) => v as String),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CreateSponsorCampaignDtoToJson(
  CreateSponsorCampaignDto instance,
) => <String, dynamic>{
  'brandName': instance.brandName,
  'duelId': instance.duelId,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
};
