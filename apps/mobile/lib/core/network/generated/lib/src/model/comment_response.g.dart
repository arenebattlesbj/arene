// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommentResponseCWProxy {
  CommentResponse id(String id);

  CommentResponse postId(String postId);

  CommentResponse userId(String userId);

  CommentResponse authorName(String authorName);

  CommentResponse isMine(bool isMine);

  CommentResponse body(String body);

  CommentResponse status(CommentResponseStatusEnum status);

  CommentResponse avatarUrl(String? avatarUrl);

  CommentResponse replyCount(int replyCount);

  CommentResponse likeCount(int likeCount);

  CommentResponse likedByMe(bool likedByMe);

  CommentResponse likedByPostAuthor(bool likedByPostAuthor);

  CommentResponse pinned(bool pinned);

  CommentResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommentResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommentResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommentResponse call({
    String id,
    String postId,
    String userId,
    String authorName,
    bool isMine,
    String body,
    CommentResponseStatusEnum status,
    String? avatarUrl,
    int replyCount,
    int likeCount,
    bool likedByMe,
    bool likedByPostAuthor,
    bool pinned,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCommentResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCommentResponse.copyWith.fieldName(...)`
class _$CommentResponseCWProxyImpl implements _$CommentResponseCWProxy {
  const _$CommentResponseCWProxyImpl(this._value);

  final CommentResponse _value;

  @override
  CommentResponse id(String id) => this(id: id);

  @override
  CommentResponse postId(String postId) => this(postId: postId);

  @override
  CommentResponse userId(String userId) => this(userId: userId);

  @override
  CommentResponse authorName(String authorName) => this(authorName: authorName);

  @override
  CommentResponse isMine(bool isMine) => this(isMine: isMine);

  @override
  CommentResponse body(String body) => this(body: body);

  @override
  CommentResponse status(CommentResponseStatusEnum status) =>
      this(status: status);

  @override
  CommentResponse avatarUrl(String? avatarUrl) => this(avatarUrl: avatarUrl);

  @override
  CommentResponse replyCount(int replyCount) => this(replyCount: replyCount);

  @override
  CommentResponse likeCount(int likeCount) => this(likeCount: likeCount);

  @override
  CommentResponse likedByMe(bool likedByMe) => this(likedByMe: likedByMe);

  @override
  CommentResponse likedByPostAuthor(bool likedByPostAuthor) =>
      this(likedByPostAuthor: likedByPostAuthor);

  @override
  CommentResponse pinned(bool pinned) => this(pinned: pinned);

  @override
  CommentResponse createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommentResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommentResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommentResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? postId = const $CopyWithPlaceholder(),
    Object? userId = const $CopyWithPlaceholder(),
    Object? authorName = const $CopyWithPlaceholder(),
    Object? isMine = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? avatarUrl = const $CopyWithPlaceholder(),
    Object? replyCount = const $CopyWithPlaceholder(),
    Object? likeCount = const $CopyWithPlaceholder(),
    Object? likedByMe = const $CopyWithPlaceholder(),
    Object? likedByPostAuthor = const $CopyWithPlaceholder(),
    Object? pinned = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return CommentResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      postId: postId == const $CopyWithPlaceholder()
          ? _value.postId
          // ignore: cast_nullable_to_non_nullable
          : postId as String,
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      authorName: authorName == const $CopyWithPlaceholder()
          ? _value.authorName
          // ignore: cast_nullable_to_non_nullable
          : authorName as String,
      isMine: isMine == const $CopyWithPlaceholder()
          ? _value.isMine
          // ignore: cast_nullable_to_non_nullable
          : isMine as bool,
      body: body == const $CopyWithPlaceholder()
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CommentResponseStatusEnum,
      avatarUrl: avatarUrl == const $CopyWithPlaceholder()
          ? _value.avatarUrl
          // ignore: cast_nullable_to_non_nullable
          : avatarUrl as String?,
      replyCount: replyCount == const $CopyWithPlaceholder()
          ? _value.replyCount
          // ignore: cast_nullable_to_non_nullable
          : replyCount as int,
      likeCount: likeCount == const $CopyWithPlaceholder()
          ? _value.likeCount
          // ignore: cast_nullable_to_non_nullable
          : likeCount as int,
      likedByMe: likedByMe == const $CopyWithPlaceholder()
          ? _value.likedByMe
          // ignore: cast_nullable_to_non_nullable
          : likedByMe as bool,
      likedByPostAuthor: likedByPostAuthor == const $CopyWithPlaceholder()
          ? _value.likedByPostAuthor
          // ignore: cast_nullable_to_non_nullable
          : likedByPostAuthor as bool,
      pinned: pinned == const $CopyWithPlaceholder()
          ? _value.pinned
          // ignore: cast_nullable_to_non_nullable
          : pinned as bool,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $CommentResponseCopyWith on CommentResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCommentResponse.copyWith(...)` or like so:`instanceOfCommentResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommentResponseCWProxy get copyWith => _$CommentResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentResponse _$CommentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CommentResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'postId',
      'userId',
      'authorName',
      'isMine',
      'body',
      'status',
      'avatarUrl',
      'replyCount',
      'likeCount',
      'likedByMe',
      'likedByPostAuthor',
      'pinned',
      'createdAt',
    ],
  );
  final val = CommentResponse(
    id: $checkedConvert('id', (v) => v as String),
    postId: $checkedConvert('postId', (v) => v as String),
    userId: $checkedConvert('userId', (v) => v as String),
    authorName: $checkedConvert('authorName', (v) => v as String),
    isMine: $checkedConvert('isMine', (v) => v as bool),
    body: $checkedConvert('body', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CommentResponseStatusEnumEnumMap, v),
    ),
    avatarUrl: $checkedConvert('avatarUrl', (v) => v as String?),
    replyCount: $checkedConvert('replyCount', (v) => (v as num).toInt()),
    likeCount: $checkedConvert('likeCount', (v) => (v as num).toInt()),
    likedByMe: $checkedConvert('likedByMe', (v) => v as bool),
    likedByPostAuthor: $checkedConvert('likedByPostAuthor', (v) => v as bool),
    pinned: $checkedConvert('pinned', (v) => v as bool),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CommentResponseToJson(CommentResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'postId': instance.postId,
      'userId': instance.userId,
      'authorName': instance.authorName,
      'isMine': instance.isMine,
      'body': instance.body,
      'status': _$CommentResponseStatusEnumEnumMap[instance.status]!,
      'avatarUrl': instance.avatarUrl,
      'replyCount': instance.replyCount,
      'likeCount': instance.likeCount,
      'likedByMe': instance.likedByMe,
      'likedByPostAuthor': instance.likedByPostAuthor,
      'pinned': instance.pinned,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$CommentResponseStatusEnumEnumMap = {
  CommentResponseStatusEnum.pendingModeration: 'pending_moderation',
  CommentResponseStatusEnum.published: 'published',
  CommentResponseStatusEnum.rejected: 'rejected',
  CommentResponseStatusEnum.withdrawn: 'withdrawn',
};
