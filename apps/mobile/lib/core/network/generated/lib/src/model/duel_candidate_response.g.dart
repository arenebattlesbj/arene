// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duel_candidate_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DuelCandidateResponseCWProxy {
  DuelCandidateResponse id(String id);

  DuelCandidateResponse name(String name);

  DuelCandidateResponse camp(DuelCandidateResponseCampEnum camp);

  DuelCandidateResponse campName(String campName);

  DuelCandidateResponse campColorId(String campColorId);

  DuelCandidateResponse profilePictureUrl(String? profilePictureUrl);

  DuelCandidateResponse media(Map<String, Object>? media);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelCandidateResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelCandidateResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelCandidateResponse call({
    String id,
    String name,
    DuelCandidateResponseCampEnum camp,
    String campName,
    String campColorId,
    String? profilePictureUrl,
    Map<String, Object>? media,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDuelCandidateResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDuelCandidateResponse.copyWith.fieldName(...)`
class _$DuelCandidateResponseCWProxyImpl
    implements _$DuelCandidateResponseCWProxy {
  const _$DuelCandidateResponseCWProxyImpl(this._value);

  final DuelCandidateResponse _value;

  @override
  DuelCandidateResponse id(String id) => this(id: id);

  @override
  DuelCandidateResponse name(String name) => this(name: name);

  @override
  DuelCandidateResponse camp(DuelCandidateResponseCampEnum camp) =>
      this(camp: camp);

  @override
  DuelCandidateResponse campName(String campName) => this(campName: campName);

  @override
  DuelCandidateResponse campColorId(String campColorId) =>
      this(campColorId: campColorId);

  @override
  DuelCandidateResponse profilePictureUrl(String? profilePictureUrl) =>
      this(profilePictureUrl: profilePictureUrl);

  @override
  DuelCandidateResponse media(Map<String, Object>? media) => this(media: media);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelCandidateResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelCandidateResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelCandidateResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? camp = const $CopyWithPlaceholder(),
    Object? campName = const $CopyWithPlaceholder(),
    Object? campColorId = const $CopyWithPlaceholder(),
    Object? profilePictureUrl = const $CopyWithPlaceholder(),
    Object? media = const $CopyWithPlaceholder(),
  }) {
    return DuelCandidateResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      camp: camp == const $CopyWithPlaceholder()
          ? _value.camp
          // ignore: cast_nullable_to_non_nullable
          : camp as DuelCandidateResponseCampEnum,
      campName: campName == const $CopyWithPlaceholder()
          ? _value.campName
          // ignore: cast_nullable_to_non_nullable
          : campName as String,
      campColorId: campColorId == const $CopyWithPlaceholder()
          ? _value.campColorId
          // ignore: cast_nullable_to_non_nullable
          : campColorId as String,
      profilePictureUrl: profilePictureUrl == const $CopyWithPlaceholder()
          ? _value.profilePictureUrl
          // ignore: cast_nullable_to_non_nullable
          : profilePictureUrl as String?,
      media: media == const $CopyWithPlaceholder()
          ? _value.media
          // ignore: cast_nullable_to_non_nullable
          : media as Map<String, Object>?,
    );
  }
}

extension $DuelCandidateResponseCopyWith on DuelCandidateResponse {
  /// Returns a callable class that can be used as follows: `instanceOfDuelCandidateResponse.copyWith(...)` or like so:`instanceOfDuelCandidateResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DuelCandidateResponseCWProxy get copyWith =>
      _$DuelCandidateResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DuelCandidateResponse _$DuelCandidateResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DuelCandidateResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'camp',
      'campName',
      'campColorId',
      'profilePictureUrl',
      'media',
    ],
  );
  final val = DuelCandidateResponse(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    camp: $checkedConvert(
      'camp',
      (v) => $enumDecode(_$DuelCandidateResponseCampEnumEnumMap, v),
    ),
    campName: $checkedConvert('campName', (v) => v as String),
    campColorId: $checkedConvert('campColorId', (v) => v as String),
    profilePictureUrl: $checkedConvert(
      'profilePictureUrl',
      (v) => v as String?,
    ),
    media: $checkedConvert(
      'media',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as Object)),
    ),
  );
  return val;
});

Map<String, dynamic> _$DuelCandidateResponseToJson(
  DuelCandidateResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'camp': _$DuelCandidateResponseCampEnumEnumMap[instance.camp]!,
  'campName': instance.campName,
  'campColorId': instance.campColorId,
  'profilePictureUrl': instance.profilePictureUrl,
  'media': instance.media,
};

const _$DuelCandidateResponseCampEnumEnumMap = {
  DuelCandidateResponseCampEnum.A: 'A',
  DuelCandidateResponseCampEnum.B: 'B',
};
