// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_controller_unread_count200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationsControllerUnreadCount200ResponseCWProxy {
  NotificationsControllerUnreadCount200Response count(int? count);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationsControllerUnreadCount200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationsControllerUnreadCount200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationsControllerUnreadCount200Response call({int? count});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationsControllerUnreadCount200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationsControllerUnreadCount200Response.copyWith.fieldName(...)`
class _$NotificationsControllerUnreadCount200ResponseCWProxyImpl
    implements _$NotificationsControllerUnreadCount200ResponseCWProxy {
  const _$NotificationsControllerUnreadCount200ResponseCWProxyImpl(this._value);

  final NotificationsControllerUnreadCount200Response _value;

  @override
  NotificationsControllerUnreadCount200Response count(int? count) =>
      this(count: count);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationsControllerUnreadCount200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationsControllerUnreadCount200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationsControllerUnreadCount200Response call({
    Object? count = const $CopyWithPlaceholder(),
  }) {
    return NotificationsControllerUnreadCount200Response(
      count: count == const $CopyWithPlaceholder()
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int?,
    );
  }
}

extension $NotificationsControllerUnreadCount200ResponseCopyWith
    on NotificationsControllerUnreadCount200Response {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationsControllerUnreadCount200Response.copyWith(...)` or like so:`instanceOfNotificationsControllerUnreadCount200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationsControllerUnreadCount200ResponseCWProxy get copyWith =>
      _$NotificationsControllerUnreadCount200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationsControllerUnreadCount200Response
_$NotificationsControllerUnreadCount200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationsControllerUnreadCount200Response', json, (
  $checkedConvert,
) {
  final val = NotificationsControllerUnreadCount200Response(
    count: $checkedConvert('count', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$NotificationsControllerUnreadCount200ResponseToJson(
  NotificationsControllerUnreadCount200Response instance,
) => <String, dynamic>{'count': ?instance.count};
