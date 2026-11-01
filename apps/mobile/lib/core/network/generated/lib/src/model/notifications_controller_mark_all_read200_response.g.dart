// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_controller_mark_all_read200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationsControllerMarkAllRead200ResponseCWProxy {
  NotificationsControllerMarkAllRead200Response updated(int? updated);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationsControllerMarkAllRead200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationsControllerMarkAllRead200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationsControllerMarkAllRead200Response call({int? updated});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationsControllerMarkAllRead200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationsControllerMarkAllRead200Response.copyWith.fieldName(...)`
class _$NotificationsControllerMarkAllRead200ResponseCWProxyImpl
    implements _$NotificationsControllerMarkAllRead200ResponseCWProxy {
  const _$NotificationsControllerMarkAllRead200ResponseCWProxyImpl(this._value);

  final NotificationsControllerMarkAllRead200Response _value;

  @override
  NotificationsControllerMarkAllRead200Response updated(int? updated) =>
      this(updated: updated);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationsControllerMarkAllRead200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationsControllerMarkAllRead200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationsControllerMarkAllRead200Response call({
    Object? updated = const $CopyWithPlaceholder(),
  }) {
    return NotificationsControllerMarkAllRead200Response(
      updated: updated == const $CopyWithPlaceholder()
          ? _value.updated
          // ignore: cast_nullable_to_non_nullable
          : updated as int?,
    );
  }
}

extension $NotificationsControllerMarkAllRead200ResponseCopyWith
    on NotificationsControllerMarkAllRead200Response {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationsControllerMarkAllRead200Response.copyWith(...)` or like so:`instanceOfNotificationsControllerMarkAllRead200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationsControllerMarkAllRead200ResponseCWProxy get copyWith =>
      _$NotificationsControllerMarkAllRead200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationsControllerMarkAllRead200Response
_$NotificationsControllerMarkAllRead200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationsControllerMarkAllRead200Response', json, (
  $checkedConvert,
) {
  final val = NotificationsControllerMarkAllRead200Response(
    updated: $checkedConvert('updated', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$NotificationsControllerMarkAllRead200ResponseToJson(
  NotificationsControllerMarkAllRead200Response instance,
) => <String, dynamic>{'updated': ?instance.updated};
