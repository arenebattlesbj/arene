// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sponsor_campaign_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SponsorCampaignPageResponseCWProxy {
  SponsorCampaignPageResponse items(List<SponsorCampaignResponse> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SponsorCampaignPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SponsorCampaignPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SponsorCampaignPageResponse call({List<SponsorCampaignResponse> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSponsorCampaignPageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSponsorCampaignPageResponse.copyWith.fieldName(...)`
class _$SponsorCampaignPageResponseCWProxyImpl
    implements _$SponsorCampaignPageResponseCWProxy {
  const _$SponsorCampaignPageResponseCWProxyImpl(this._value);

  final SponsorCampaignPageResponse _value;

  @override
  SponsorCampaignPageResponse items(List<SponsorCampaignResponse> items) =>
      this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SponsorCampaignPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SponsorCampaignPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SponsorCampaignPageResponse call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return SponsorCampaignPageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<SponsorCampaignResponse>,
    );
  }
}

extension $SponsorCampaignPageResponseCopyWith on SponsorCampaignPageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSponsorCampaignPageResponse.copyWith(...)` or like so:`instanceOfSponsorCampaignPageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SponsorCampaignPageResponseCWProxy get copyWith =>
      _$SponsorCampaignPageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SponsorCampaignPageResponse _$SponsorCampaignPageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SponsorCampaignPageResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = SponsorCampaignPageResponse(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => SponsorCampaignResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SponsorCampaignPageResponseToJson(
  SponsorCampaignPageResponse instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
