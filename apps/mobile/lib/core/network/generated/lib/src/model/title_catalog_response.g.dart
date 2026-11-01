// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_catalog_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TitleCatalogResponseCWProxy {
  TitleCatalogResponse items(List<TitleCatalogItemResponse> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TitleCatalogResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TitleCatalogResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TitleCatalogResponse call({List<TitleCatalogItemResponse> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTitleCatalogResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTitleCatalogResponse.copyWith.fieldName(...)`
class _$TitleCatalogResponseCWProxyImpl
    implements _$TitleCatalogResponseCWProxy {
  const _$TitleCatalogResponseCWProxyImpl(this._value);

  final TitleCatalogResponse _value;

  @override
  TitleCatalogResponse items(List<TitleCatalogItemResponse> items) =>
      this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TitleCatalogResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TitleCatalogResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TitleCatalogResponse call({Object? items = const $CopyWithPlaceholder()}) {
    return TitleCatalogResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<TitleCatalogItemResponse>,
    );
  }
}

extension $TitleCatalogResponseCopyWith on TitleCatalogResponse {
  /// Returns a callable class that can be used as follows: `instanceOfTitleCatalogResponse.copyWith(...)` or like so:`instanceOfTitleCatalogResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TitleCatalogResponseCWProxy get copyWith =>
      _$TitleCatalogResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TitleCatalogResponse _$TitleCatalogResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TitleCatalogResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = TitleCatalogResponse(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => TitleCatalogItemResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$TitleCatalogResponseToJson(
  TitleCatalogResponse instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
