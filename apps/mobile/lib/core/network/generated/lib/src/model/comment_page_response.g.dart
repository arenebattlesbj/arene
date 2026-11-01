// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommentPageResponseCWProxy {
  CommentPageResponse items(List<CommentResponse> items);

  CommentPageResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommentPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommentPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommentPageResponse call({List<CommentResponse> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCommentPageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCommentPageResponse.copyWith.fieldName(...)`
class _$CommentPageResponseCWProxyImpl implements _$CommentPageResponseCWProxy {
  const _$CommentPageResponseCWProxyImpl(this._value);

  final CommentPageResponse _value;

  @override
  CommentPageResponse items(List<CommentResponse> items) => this(items: items);

  @override
  CommentPageResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommentPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommentPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommentPageResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return CommentPageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CommentResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $CommentPageResponseCopyWith on CommentPageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCommentPageResponse.copyWith(...)` or like so:`instanceOfCommentPageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommentPageResponseCWProxy get copyWith =>
      _$CommentPageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentPageResponse _$CommentPageResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CommentPageResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = CommentPageResponse(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => CommentResponse.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CommentPageResponseToJson(
  CommentPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
