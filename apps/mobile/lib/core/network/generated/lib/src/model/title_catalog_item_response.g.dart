// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_catalog_item_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TitleCatalogItemResponseCWProxy {
  TitleCatalogItemResponse code(String code);

  TitleCatalogItemResponse name(String name);

  TitleCatalogItemResponse family(TitleCatalogItemResponseFamilyEnum family);

  TitleCatalogItemResponse selected(bool selected);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TitleCatalogItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TitleCatalogItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TitleCatalogItemResponse call({
    String code,
    String name,
    TitleCatalogItemResponseFamilyEnum family,
    bool selected,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTitleCatalogItemResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTitleCatalogItemResponse.copyWith.fieldName(...)`
class _$TitleCatalogItemResponseCWProxyImpl
    implements _$TitleCatalogItemResponseCWProxy {
  const _$TitleCatalogItemResponseCWProxyImpl(this._value);

  final TitleCatalogItemResponse _value;

  @override
  TitleCatalogItemResponse code(String code) => this(code: code);

  @override
  TitleCatalogItemResponse name(String name) => this(name: name);

  @override
  TitleCatalogItemResponse family(TitleCatalogItemResponseFamilyEnum family) =>
      this(family: family);

  @override
  TitleCatalogItemResponse selected(bool selected) => this(selected: selected);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TitleCatalogItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TitleCatalogItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TitleCatalogItemResponse call({
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? family = const $CopyWithPlaceholder(),
    Object? selected = const $CopyWithPlaceholder(),
  }) {
    return TitleCatalogItemResponse(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      family: family == const $CopyWithPlaceholder()
          ? _value.family
          // ignore: cast_nullable_to_non_nullable
          : family as TitleCatalogItemResponseFamilyEnum,
      selected: selected == const $CopyWithPlaceholder()
          ? _value.selected
          // ignore: cast_nullable_to_non_nullable
          : selected as bool,
    );
  }
}

extension $TitleCatalogItemResponseCopyWith on TitleCatalogItemResponse {
  /// Returns a callable class that can be used as follows: `instanceOfTitleCatalogItemResponse.copyWith(...)` or like so:`instanceOfTitleCatalogItemResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TitleCatalogItemResponseCWProxy get copyWith =>
      _$TitleCatalogItemResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TitleCatalogItemResponse _$TitleCatalogItemResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TitleCatalogItemResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['code', 'name', 'family', 'selected']);
  final val = TitleCatalogItemResponse(
    code: $checkedConvert('code', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    family: $checkedConvert(
      'family',
      (v) => $enumDecode(_$TitleCatalogItemResponseFamilyEnumEnumMap, v),
    ),
    selected: $checkedConvert('selected', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$TitleCatalogItemResponseToJson(
  TitleCatalogItemResponse instance,
) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
  'family': _$TitleCatalogItemResponseFamilyEnumEnumMap[instance.family]!,
  'selected': instance.selected,
};

const _$TitleCatalogItemResponseFamilyEnumEnumMap = {
  TitleCatalogItemResponseFamilyEnum.creator: 'creator',
  TitleCatalogItemResponseFamilyEnum.voter: 'voter',
  TitleCatalogItemResponseFamilyEnum.tribe: 'tribe',
};
