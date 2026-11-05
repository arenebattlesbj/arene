// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PostResponseCWProxy {
  PostResponse id(String id);

  PostResponse ownerId(String ownerId);

  PostResponse ownerName(String ownerName);

  PostResponse ownerAvatarUrl(String? ownerAvatarUrl);

  PostResponse ownerFollowed(bool ownerFollowed);

  PostResponse ownerVerified(bool ownerVerified);

  PostResponse isMine(bool isMine);

  PostResponse body(String? body);

  PostResponse kind(PostResponseKindEnum kind);

  PostResponse visibility(PostResponseVisibilityEnum visibility);

  PostResponse status(PostResponseStatusEnum status);

  PostResponse createdAt(DateTime createdAt);

  PostResponse media(List<MediaVariantResponse> media);

  PostResponse likeCount(int likeCount);

  PostResponse commentCount(int commentCount);

  PostResponse liked(bool liked);

  PostResponse saved(bool saved);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PostResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PostResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PostResponse call({
    String id,
    String ownerId,
    String ownerName,
    String? ownerAvatarUrl,
    bool ownerFollowed,
    bool ownerVerified,
    bool isMine,
    String? body,
    PostResponseKindEnum kind,
    PostResponseVisibilityEnum visibility,
    PostResponseStatusEnum status,
    DateTime createdAt,
    List<MediaVariantResponse> media,
    int likeCount,
    int commentCount,
    bool liked,
    bool saved,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPostResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPostResponse.copyWith.fieldName(...)`
class _$PostResponseCWProxyImpl implements _$PostResponseCWProxy {
  const _$PostResponseCWProxyImpl(this._value);

  final PostResponse _value;

  @override
  PostResponse id(String id) => this(id: id);

  @override
  PostResponse ownerId(String ownerId) => this(ownerId: ownerId);

  @override
  PostResponse ownerName(String ownerName) => this(ownerName: ownerName);

  @override
  PostResponse ownerAvatarUrl(String? ownerAvatarUrl) =>
      this(ownerAvatarUrl: ownerAvatarUrl);

  @override
  PostResponse ownerFollowed(bool ownerFollowed) =>
      this(ownerFollowed: ownerFollowed);

  @override
  PostResponse ownerVerified(bool ownerVerified) =>
      this(ownerVerified: ownerVerified);

  @override
  PostResponse isMine(bool isMine) => this(isMine: isMine);

  @override
  PostResponse body(String? body) => this(body: body);

  @override
  PostResponse kind(PostResponseKindEnum kind) => this(kind: kind);

  @override
  PostResponse visibility(PostResponseVisibilityEnum visibility) =>
      this(visibility: visibility);

  @override
  PostResponse status(PostResponseStatusEnum status) => this(status: status);

  @override
  PostResponse createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  PostResponse media(List<MediaVariantResponse> media) => this(media: media);

  @override
  PostResponse likeCount(int likeCount) => this(likeCount: likeCount);

  @override
  PostResponse commentCount(int commentCount) =>
      this(commentCount: commentCount);

  @override
  PostResponse liked(bool liked) => this(liked: liked);

  @override
  PostResponse saved(bool saved) => this(saved: saved);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PostResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PostResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PostResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? ownerId = const $CopyWithPlaceholder(),
    Object? ownerName = const $CopyWithPlaceholder(),
    Object? ownerAvatarUrl = const $CopyWithPlaceholder(),
    Object? ownerFollowed = const $CopyWithPlaceholder(),
    Object? ownerVerified = const $CopyWithPlaceholder(),
    Object? isMine = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? media = const $CopyWithPlaceholder(),
    Object? likeCount = const $CopyWithPlaceholder(),
    Object? commentCount = const $CopyWithPlaceholder(),
    Object? liked = const $CopyWithPlaceholder(),
    Object? saved = const $CopyWithPlaceholder(),
  }) {
    return PostResponse(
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
      ownerFollowed: ownerFollowed == const $CopyWithPlaceholder()
          ? _value.ownerFollowed
          // ignore: cast_nullable_to_non_nullable
          : ownerFollowed as bool,
      ownerVerified: ownerVerified == const $CopyWithPlaceholder()
          ? _value.ownerVerified
          // ignore: cast_nullable_to_non_nullable
          : ownerVerified as bool,
      isMine: isMine == const $CopyWithPlaceholder()
          ? _value.isMine
          // ignore: cast_nullable_to_non_nullable
          : isMine as bool,
      body: body == const $CopyWithPlaceholder()
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String?,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as PostResponseKindEnum,
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as PostResponseVisibilityEnum,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as PostResponseStatusEnum,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      media: media == const $CopyWithPlaceholder()
          ? _value.media
          // ignore: cast_nullable_to_non_nullable
          : media as List<MediaVariantResponse>,
      likeCount: likeCount == const $CopyWithPlaceholder()
          ? _value.likeCount
          // ignore: cast_nullable_to_non_nullable
          : likeCount as int,
      commentCount: commentCount == const $CopyWithPlaceholder()
          ? _value.commentCount
          // ignore: cast_nullable_to_non_nullable
          : commentCount as int,
      liked: liked == const $CopyWithPlaceholder()
          ? _value.liked
          // ignore: cast_nullable_to_non_nullable
          : liked as bool,
      saved: saved == const $CopyWithPlaceholder()
          ? _value.saved
          // ignore: cast_nullable_to_non_nullable
          : saved as bool,
    );
  }
}

extension $PostResponseCopyWith on PostResponse {
  /// Returns a callable class that can be used as follows: `instanceOfPostResponse.copyWith(...)` or like so:`instanceOfPostResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PostResponseCWProxy get copyWith => _$PostResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostResponse _$PostResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PostResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'ownerId',
      'ownerName',
      'ownerAvatarUrl',
      'ownerFollowed',
      'ownerVerified',
      'isMine',
      'body',
      'kind',
      'visibility',
      'status',
      'createdAt',
      'media',
      'likeCount',
      'commentCount',
      'liked',
      'saved',
    ],
  );
  final val = PostResponse(
    id: $checkedConvert('id', (v) => v as String),
    ownerId: $checkedConvert('ownerId', (v) => v as String),
    ownerName: $checkedConvert('ownerName', (v) => v as String),
    ownerAvatarUrl: $checkedConvert('ownerAvatarUrl', (v) => v as String?),
    ownerFollowed: $checkedConvert('ownerFollowed', (v) => v as bool),
    ownerVerified: $checkedConvert('ownerVerified', (v) => v as bool),
    isMine: $checkedConvert('isMine', (v) => v as bool),
    body: $checkedConvert('body', (v) => v as String?),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$PostResponseKindEnumEnumMap, v),
    ),
    visibility: $checkedConvert(
      'visibility',
      (v) => $enumDecode(_$PostResponseVisibilityEnumEnumMap, v),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$PostResponseStatusEnumEnumMap, v),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    media: $checkedConvert(
      'media',
      (v) => (v as List<dynamic>)
          .map((e) => MediaVariantResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    likeCount: $checkedConvert('likeCount', (v) => (v as num).toInt()),
    commentCount: $checkedConvert('commentCount', (v) => (v as num).toInt()),
    liked: $checkedConvert('liked', (v) => v as bool),
    saved: $checkedConvert('saved', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$PostResponseToJson(PostResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ownerId': instance.ownerId,
      'ownerName': instance.ownerName,
      'ownerAvatarUrl': instance.ownerAvatarUrl,
      'ownerFollowed': instance.ownerFollowed,
      'ownerVerified': instance.ownerVerified,
      'isMine': instance.isMine,
      'body': instance.body,
      'kind': _$PostResponseKindEnumEnumMap[instance.kind]!,
      'visibility': _$PostResponseVisibilityEnumEnumMap[instance.visibility]!,
      'status': _$PostResponseStatusEnumEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'media': instance.media.map((e) => e.toJson()).toList(),
      'likeCount': instance.likeCount,
      'commentCount': instance.commentCount,
      'liked': instance.liked,
      'saved': instance.saved,
    };

const _$PostResponseKindEnumEnumMap = {
  PostResponseKindEnum.normal: 'normal',
  PostResponseKindEnum.avatarUpdate: 'avatar_update',
  PostResponseKindEnum.coverUpdate: 'cover_update',
};

const _$PostResponseVisibilityEnumEnumMap = {
  PostResponseVisibilityEnum.public: 'public',
  PostResponseVisibilityEnum.followers: 'followers',
};

const _$PostResponseStatusEnumEnumMap = {
  PostResponseStatusEnum.pendingModeration: 'pending_moderation',
  PostResponseStatusEnum.published: 'published',
  PostResponseStatusEnum.rejected: 'rejected',
  PostResponseStatusEnum.withdrawn: 'withdrawn',
};
