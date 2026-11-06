// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_live_camp_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicLiveCampResponseCWProxy {
  PublicLiveCampResponse creatorId(String creatorId);

  PublicLiveCampResponse creatorName(String creatorName);

  PublicLiveCampResponse avatarUrl(String? avatarUrl);

  PublicLiveCampResponse campName(String campName);

  PublicLiveCampResponse campColorId(
    PublicLiveCampResponseCampColorIdEnum campColorId,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicLiveCampResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicLiveCampResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicLiveCampResponse call({
    String creatorId,
    String creatorName,
    String? avatarUrl,
    String campName,
    PublicLiveCampResponseCampColorIdEnum campColorId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicLiveCampResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicLiveCampResponse.copyWith.fieldName(...)`
class _$PublicLiveCampResponseCWProxyImpl
    implements _$PublicLiveCampResponseCWProxy {
  const _$PublicLiveCampResponseCWProxyImpl(this._value);

  final PublicLiveCampResponse _value;

  @override
  PublicLiveCampResponse creatorId(String creatorId) =>
      this(creatorId: creatorId);

  @override
  PublicLiveCampResponse creatorName(String creatorName) =>
      this(creatorName: creatorName);

  @override
  PublicLiveCampResponse avatarUrl(String? avatarUrl) =>
      this(avatarUrl: avatarUrl);

  @override
  PublicLiveCampResponse campName(String campName) => this(campName: campName);

  @override
  PublicLiveCampResponse campColorId(
    PublicLiveCampResponseCampColorIdEnum campColorId,
  ) => this(campColorId: campColorId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicLiveCampResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicLiveCampResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicLiveCampResponse call({
    Object? creatorId = const $CopyWithPlaceholder(),
    Object? creatorName = const $CopyWithPlaceholder(),
    Object? avatarUrl = const $CopyWithPlaceholder(),
    Object? campName = const $CopyWithPlaceholder(),
    Object? campColorId = const $CopyWithPlaceholder(),
  }) {
    return PublicLiveCampResponse(
      creatorId: creatorId == const $CopyWithPlaceholder()
          ? _value.creatorId
          // ignore: cast_nullable_to_non_nullable
          : creatorId as String,
      creatorName: creatorName == const $CopyWithPlaceholder()
          ? _value.creatorName
          // ignore: cast_nullable_to_non_nullable
          : creatorName as String,
      avatarUrl: avatarUrl == const $CopyWithPlaceholder()
          ? _value.avatarUrl
          // ignore: cast_nullable_to_non_nullable
          : avatarUrl as String?,
      campName: campName == const $CopyWithPlaceholder()
          ? _value.campName
          // ignore: cast_nullable_to_non_nullable
          : campName as String,
      campColorId: campColorId == const $CopyWithPlaceholder()
          ? _value.campColorId
          // ignore: cast_nullable_to_non_nullable
          : campColorId as PublicLiveCampResponseCampColorIdEnum,
    );
  }
}

extension $PublicLiveCampResponseCopyWith on PublicLiveCampResponse {
  /// Returns a callable class that can be used as follows: `instanceOfPublicLiveCampResponse.copyWith(...)` or like so:`instanceOfPublicLiveCampResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicLiveCampResponseCWProxy get copyWith =>
      _$PublicLiveCampResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicLiveCampResponse _$PublicLiveCampResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicLiveCampResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'creatorId',
      'creatorName',
      'avatarUrl',
      'campName',
      'campColorId',
    ],
  );
  final val = PublicLiveCampResponse(
    creatorId: $checkedConvert('creatorId', (v) => v as String),
    creatorName: $checkedConvert('creatorName', (v) => v as String),
    avatarUrl: $checkedConvert('avatarUrl', (v) => v as String?),
    campName: $checkedConvert('campName', (v) => v as String),
    campColorId: $checkedConvert(
      'campColorId',
      (v) => $enumDecode(_$PublicLiveCampResponseCampColorIdEnumEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicLiveCampResponseToJson(
  PublicLiveCampResponse instance,
) => <String, dynamic>{
  'creatorId': instance.creatorId,
  'creatorName': instance.creatorName,
  'avatarUrl': instance.avatarUrl,
  'campName': instance.campName,
  'campColorId':
      _$PublicLiveCampResponseCampColorIdEnumEnumMap[instance.campColorId]!,
};

const _$PublicLiveCampResponseCampColorIdEnumEnumMap = {
  PublicLiveCampResponseCampColorIdEnum.lagoon: 'lagoon',
  PublicLiveCampResponseCampColorIdEnum.electricBlue: 'electric_blue',
  PublicLiveCampResponseCampColorIdEnum.jade: 'jade',
  PublicLiveCampResponseCampColorIdEnum.violet: 'violet',
  PublicLiveCampResponseCampColorIdEnum.rose: 'rose',
  PublicLiveCampResponseCampColorIdEnum.coral: 'coral',
  PublicLiveCampResponseCampColorIdEnum.turquoise: 'turquoise',
  PublicLiveCampResponseCampColorIdEnum.citron: 'citron',
};
