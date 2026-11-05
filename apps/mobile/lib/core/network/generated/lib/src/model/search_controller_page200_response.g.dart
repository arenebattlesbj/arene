// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_controller_page200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SearchControllerPage200ResponseCWProxy {
  SearchControllerPage200Response items(List<Map<String, Object>>? items);

  SearchControllerPage200Response nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SearchControllerPage200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SearchControllerPage200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  SearchControllerPage200Response call({
    List<Map<String, Object>>? items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSearchControllerPage200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSearchControllerPage200Response.copyWith.fieldName(...)`
class _$SearchControllerPage200ResponseCWProxyImpl
    implements _$SearchControllerPage200ResponseCWProxy {
  const _$SearchControllerPage200ResponseCWProxyImpl(this._value);

  final SearchControllerPage200Response _value;

  @override
  SearchControllerPage200Response items(List<Map<String, Object>>? items) =>
      this(items: items);

  @override
  SearchControllerPage200Response nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SearchControllerPage200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SearchControllerPage200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  SearchControllerPage200Response call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return SearchControllerPage200Response(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Map<String, Object>>?,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $SearchControllerPage200ResponseCopyWith
    on SearchControllerPage200Response {
  /// Returns a callable class that can be used as follows: `instanceOfSearchControllerPage200Response.copyWith(...)` or like so:`instanceOfSearchControllerPage200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SearchControllerPage200ResponseCWProxy get copyWith =>
      _$SearchControllerPage200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchControllerPage200Response _$SearchControllerPage200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SearchControllerPage200Response', json, ($checkedConvert) {
  final val = SearchControllerPage200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => (e as Map<String, dynamic>).map(
              (k, e) => MapEntry(k, e as Object),
            ),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$SearchControllerPage200ResponseToJson(
  SearchControllerPage200Response instance,
) => <String, dynamic>{
  'items': ?instance.items,
  'nextCursor': ?instance.nextCursor,
};
