// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContentPageResponseCWProxy {
  ContentPageResponse items(List<PostResponse> items);

  ContentPageResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContentPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContentPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ContentPageResponse call({List<PostResponse> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContentPageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContentPageResponse.copyWith.fieldName(...)`
class _$ContentPageResponseCWProxyImpl implements _$ContentPageResponseCWProxy {
  const _$ContentPageResponseCWProxyImpl(this._value);

  final ContentPageResponse _value;

  @override
  ContentPageResponse items(List<PostResponse> items) => this(items: items);

  @override
  ContentPageResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContentPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContentPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ContentPageResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return ContentPageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PostResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $ContentPageResponseCopyWith on ContentPageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfContentPageResponse.copyWith(...)` or like so:`instanceOfContentPageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContentPageResponseCWProxy get copyWith =>
      _$ContentPageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContentPageResponse _$ContentPageResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContentPageResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = ContentPageResponse(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => PostResponse.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ContentPageResponseToJson(
  ContentPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
