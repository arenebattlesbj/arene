// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_controller_mark_read200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationsControllerMarkRead200ResponseCWProxy {
  NotificationsControllerMarkRead200Response read(bool? read);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationsControllerMarkRead200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationsControllerMarkRead200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationsControllerMarkRead200Response call({bool? read});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationsControllerMarkRead200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationsControllerMarkRead200Response.copyWith.fieldName(...)`
class _$NotificationsControllerMarkRead200ResponseCWProxyImpl
    implements _$NotificationsControllerMarkRead200ResponseCWProxy {
  const _$NotificationsControllerMarkRead200ResponseCWProxyImpl(this._value);

  final NotificationsControllerMarkRead200Response _value;

  @override
  NotificationsControllerMarkRead200Response read(bool? read) =>
      this(read: read);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationsControllerMarkRead200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationsControllerMarkRead200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationsControllerMarkRead200Response call({
    Object? read = const $CopyWithPlaceholder(),
  }) {
    return NotificationsControllerMarkRead200Response(
      read: read == const $CopyWithPlaceholder()
          ? _value.read
          // ignore: cast_nullable_to_non_nullable
          : read as bool?,
    );
  }
}

extension $NotificationsControllerMarkRead200ResponseCopyWith
    on NotificationsControllerMarkRead200Response {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationsControllerMarkRead200Response.copyWith(...)` or like so:`instanceOfNotificationsControllerMarkRead200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationsControllerMarkRead200ResponseCWProxy get copyWith =>
      _$NotificationsControllerMarkRead200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationsControllerMarkRead200Response
_$NotificationsControllerMarkRead200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationsControllerMarkRead200Response', json, (
  $checkedConvert,
) {
  final val = NotificationsControllerMarkRead200Response(
    read: $checkedConvert('read', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$NotificationsControllerMarkRead200ResponseToJson(
  NotificationsControllerMarkRead200Response instance,
) => <String, dynamic>{'read': ?instance.read};
