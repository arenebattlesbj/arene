// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationPageResponseCWProxy {
  NotificationPageResponse items(List<NotificationResponse> items);

  NotificationPageResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPageResponse call({
    List<NotificationResponse> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationPageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationPageResponse.copyWith.fieldName(...)`
class _$NotificationPageResponseCWProxyImpl
    implements _$NotificationPageResponseCWProxy {
  const _$NotificationPageResponseCWProxyImpl(this._value);

  final NotificationPageResponse _value;

  @override
  NotificationPageResponse items(List<NotificationResponse> items) =>
      this(items: items);

  @override
  NotificationPageResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPageResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return NotificationPageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<NotificationResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $NotificationPageResponseCopyWith on NotificationPageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationPageResponse.copyWith(...)` or like so:`instanceOfNotificationPageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationPageResponseCWProxy get copyWith =>
      _$NotificationPageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPageResponse _$NotificationPageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationPageResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = NotificationPageResponse(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => NotificationResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$NotificationPageResponseToJson(
  NotificationPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
