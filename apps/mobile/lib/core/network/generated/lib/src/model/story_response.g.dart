// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StoryResponseCWProxy {
  StoryResponse id(String id);

  StoryResponse ownerId(String ownerId);

  StoryResponse ownerName(String ownerName);

  StoryResponse ownerAvatarUrl(String? ownerAvatarUrl);

  StoryResponse isMine(bool isMine);

  StoryResponse visibility(StoryResponseVisibilityEnum visibility);

  StoryResponse status(StoryResponseStatusEnum status);

  StoryResponse createdAt(DateTime createdAt);

  StoryResponse expiresAt(DateTime expiresAt);

  StoryResponse media(List<MediaVariantResponse> media);

  StoryResponse viewed(bool viewed);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  StoryResponse call({
    String id,
    String ownerId,
    String ownerName,
    String? ownerAvatarUrl,
    bool isMine,
    StoryResponseVisibilityEnum visibility,
    StoryResponseStatusEnum status,
    DateTime createdAt,
    DateTime expiresAt,
    List<MediaVariantResponse> media,
    bool viewed,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStoryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStoryResponse.copyWith.fieldName(...)`
class _$StoryResponseCWProxyImpl implements _$StoryResponseCWProxy {
  const _$StoryResponseCWProxyImpl(this._value);

  final StoryResponse _value;

  @override
  StoryResponse id(String id) => this(id: id);

  @override
  StoryResponse ownerId(String ownerId) => this(ownerId: ownerId);

  @override
  StoryResponse ownerName(String ownerName) => this(ownerName: ownerName);

  @override
  StoryResponse ownerAvatarUrl(String? ownerAvatarUrl) =>
      this(ownerAvatarUrl: ownerAvatarUrl);

  @override
  StoryResponse isMine(bool isMine) => this(isMine: isMine);

  @override
  StoryResponse visibility(StoryResponseVisibilityEnum visibility) =>
      this(visibility: visibility);

  @override
  StoryResponse status(StoryResponseStatusEnum status) => this(status: status);

  @override
  StoryResponse createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  StoryResponse expiresAt(DateTime expiresAt) => this(expiresAt: expiresAt);

  @override
  StoryResponse media(List<MediaVariantResponse> media) => this(media: media);

  @override
  StoryResponse viewed(bool viewed) => this(viewed: viewed);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  StoryResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? ownerId = const $CopyWithPlaceholder(),
    Object? ownerName = const $CopyWithPlaceholder(),
    Object? ownerAvatarUrl = const $CopyWithPlaceholder(),
    Object? isMine = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? media = const $CopyWithPlaceholder(),
    Object? viewed = const $CopyWithPlaceholder(),
  }) {
    return StoryResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      ownerId: ownerId == const $CopyWithPlaceholder()
          ? _value.ownerId
          // ignore: cast_nullable_to_non_nullable
          : ownerId as String,
      ownerName: ownerName == const $CopyWithPlaceholder()
          ? _value.ownerName
          // ignore: cast_nullable_to_non_nullable
          : ownerName as String,
      ownerAvatarUrl: ownerAvatarUrl == const $CopyWithPlaceholder()
          ? _value.ownerAvatarUrl
          // ignore: cast_nullable_to_non_nullable
          : ownerAvatarUrl as String?,
      isMine: isMine == const $CopyWithPlaceholder()
          ? _value.isMine
          // ignore: cast_nullable_to_non_nullable
          : isMine as bool,
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as StoryResponseVisibilityEnum,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as StoryResponseStatusEnum,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
      media: media == const $CopyWithPlaceholder()
          ? _value.media
          // ignore: cast_nullable_to_non_nullable
          : media as List<MediaVariantResponse>,
      viewed: viewed == const $CopyWithPlaceholder()
          ? _value.viewed
          // ignore: cast_nullable_to_non_nullable
          : viewed as bool,
    );
  }
}

extension $StoryResponseCopyWith on StoryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfStoryResponse.copyWith(...)` or like so:`instanceOfStoryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StoryResponseCWProxy get copyWith => _$StoryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoryResponse _$StoryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StoryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'ownerId',
      'ownerName',
      'ownerAvatarUrl',
      'isMine',
      'visibility',
      'status',
      'createdAt',
      'expiresAt',
      'media',
      'viewed',
    ],
  );
  final val = StoryResponse(
    id: $checkedConvert('id', (v) => v as String),
    ownerId: $checkedConvert('ownerId', (v) => v as String),
    ownerName: $checkedConvert('ownerName', (v) => v as String),
    ownerAvatarUrl: $checkedConvert('ownerAvatarUrl', (v) => v as String?),
    isMine: $checkedConvert('isMine', (v) => v as bool),
    visibility: $checkedConvert(
      'visibility',
      (v) => $enumDecode(_$StoryResponseVisibilityEnumEnumMap, v),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$StoryResponseStatusEnumEnumMap, v),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    expiresAt: $checkedConvert('expiresAt', (v) => DateTime.parse(v as String)),
    media: $checkedConvert(
      'media',
      (v) => (v as List<dynamic>)
          .map((e) => MediaVariantResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    viewed: $checkedConvert('viewed', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$StoryResponseToJson(StoryResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ownerId': instance.ownerId,
      'ownerName': instance.ownerName,
      'ownerAvatarUrl': instance.ownerAvatarUrl,
      'isMine': instance.isMine,
      'visibility': _$StoryResponseVisibilityEnumEnumMap[instance.visibility]!,
      'status': _$StoryResponseStatusEnumEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'expiresAt': instance.expiresAt.toIso8601String(),
      'media': instance.media.map((e) => e.toJson()).toList(),
      'viewed': instance.viewed,
    };

const _$StoryResponseVisibilityEnumEnumMap = {
  StoryResponseVisibilityEnum.public: 'public',
  StoryResponseVisibilityEnum.followers: 'followers',
};

const _$StoryResponseStatusEnumEnumMap = {
  StoryResponseStatusEnum.pendingModeration: 'pending_moderation',
  StoryResponseStatusEnum.published: 'published',
  StoryResponseStatusEnum.rejected: 'rejected',
  StoryResponseStatusEnum.withdrawn: 'withdrawn',
};
