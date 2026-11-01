// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_connections_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProfileConnectionsPageResponseCWProxy {
  ProfileConnectionsPageResponse items(List<ProfileConnectionResponse> items);

  ProfileConnectionsPageResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileConnectionsPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileConnectionsPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileConnectionsPageResponse call({
    List<ProfileConnectionResponse> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfProfileConnectionsPageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfProfileConnectionsPageResponse.copyWith.fieldName(...)`
class _$ProfileConnectionsPageResponseCWProxyImpl
    implements _$ProfileConnectionsPageResponseCWProxy {
  const _$ProfileConnectionsPageResponseCWProxyImpl(this._value);

  final ProfileConnectionsPageResponse _value;

  @override
  ProfileConnectionsPageResponse items(List<ProfileConnectionResponse> items) =>
      this(items: items);

  @override
  ProfileConnectionsPageResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileConnectionsPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileConnectionsPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileConnectionsPageResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return ProfileConnectionsPageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ProfileConnectionResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $ProfileConnectionsPageResponseCopyWith
    on ProfileConnectionsPageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfProfileConnectionsPageResponse.copyWith(...)` or like so:`instanceOfProfileConnectionsPageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProfileConnectionsPageResponseCWProxy get copyWith =>
      _$ProfileConnectionsPageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileConnectionsPageResponse _$ProfileConnectionsPageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProfileConnectionsPageResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = ProfileConnectionsPageResponse(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                ProfileConnectionResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ProfileConnectionsPageResponseToJson(
  ProfileConnectionsPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
