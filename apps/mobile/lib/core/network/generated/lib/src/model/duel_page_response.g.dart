// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duel_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DuelPageResponseCWProxy {
  DuelPageResponse items(List<Map<String, Object>> items);

  DuelPageResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelPageResponse call({List<Map<String, Object>> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDuelPageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDuelPageResponse.copyWith.fieldName(...)`
class _$DuelPageResponseCWProxyImpl implements _$DuelPageResponseCWProxy {
  const _$DuelPageResponseCWProxyImpl(this._value);

  final DuelPageResponse _value;

  @override
  DuelPageResponse items(List<Map<String, Object>> items) => this(items: items);

  @override
  DuelPageResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelPageResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return DuelPageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Map<String, Object>>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $DuelPageResponseCopyWith on DuelPageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfDuelPageResponse.copyWith(...)` or like so:`instanceOfDuelPageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DuelPageResponseCWProxy get copyWith => _$DuelPageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DuelPageResponse _$DuelPageResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DuelPageResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = DuelPageResponse(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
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

Map<String, dynamic> _$DuelPageResponseToJson(DuelPageResponse instance) =>
    <String, dynamic>{
      'items': instance.items,
      'nextCursor': ?instance.nextCursor,
    };
