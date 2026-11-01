// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'like_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LikeResponseCWProxy {
  LikeResponse postId(String postId);

  LikeResponse liked(bool liked);

  LikeResponse likeCount(int likeCount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LikeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LikeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LikeResponse call({String postId, bool liked, int likeCount});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLikeResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLikeResponse.copyWith.fieldName(...)`
class _$LikeResponseCWProxyImpl implements _$LikeResponseCWProxy {
  const _$LikeResponseCWProxyImpl(this._value);

  final LikeResponse _value;

  @override
  LikeResponse postId(String postId) => this(postId: postId);

  @override
  LikeResponse liked(bool liked) => this(liked: liked);

  @override
  LikeResponse likeCount(int likeCount) => this(likeCount: likeCount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LikeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LikeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LikeResponse call({
    Object? postId = const $CopyWithPlaceholder(),
    Object? liked = const $CopyWithPlaceholder(),
    Object? likeCount = const $CopyWithPlaceholder(),
  }) {
    return LikeResponse(
      postId: postId == const $CopyWithPlaceholder()
          ? _value.postId
          // ignore: cast_nullable_to_non_nullable
          : postId as String,
      liked: liked == const $CopyWithPlaceholder()
          ? _value.liked
          // ignore: cast_nullable_to_non_nullable
          : liked as bool,
      likeCount: likeCount == const $CopyWithPlaceholder()
          ? _value.likeCount
          // ignore: cast_nullable_to_non_nullable
          : likeCount as int,
    );
  }
}

extension $LikeResponseCopyWith on LikeResponse {
  /// Returns a callable class that can be used as follows: `instanceOfLikeResponse.copyWith(...)` or like so:`instanceOfLikeResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LikeResponseCWProxy get copyWith => _$LikeResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LikeResponse _$LikeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LikeResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['postId', 'liked', 'likeCount']);
      final val = LikeResponse(
        postId: $checkedConvert('postId', (v) => v as String),
        liked: $checkedConvert('liked', (v) => v as bool),
        likeCount: $checkedConvert('likeCount', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$LikeResponseToJson(LikeResponse instance) =>
    <String, dynamic>{
      'postId': instance.postId,
      'liked': instance.liked,
      'likeCount': instance.likeCount,
    };
