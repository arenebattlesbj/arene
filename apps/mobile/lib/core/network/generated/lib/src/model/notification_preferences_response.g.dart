// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationPreferencesResponseCWProxy {
  NotificationPreferencesResponse items(
    List<NotificationPreferenceResponse> items,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPreferencesResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPreferencesResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPreferencesResponse call({
    List<NotificationPreferenceResponse> items,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationPreferencesResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationPreferencesResponse.copyWith.fieldName(...)`
class _$NotificationPreferencesResponseCWProxyImpl
    implements _$NotificationPreferencesResponseCWProxy {
  const _$NotificationPreferencesResponseCWProxyImpl(this._value);

  final NotificationPreferencesResponse _value;

  @override
  NotificationPreferencesResponse items(
    List<NotificationPreferenceResponse> items,
  ) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPreferencesResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPreferencesResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPreferencesResponse call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return NotificationPreferencesResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<NotificationPreferenceResponse>,
    );
  }
}

extension $NotificationPreferencesResponseCopyWith
    on NotificationPreferencesResponse {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationPreferencesResponse.copyWith(...)` or like so:`instanceOfNotificationPreferencesResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationPreferencesResponseCWProxy get copyWith =>
      _$NotificationPreferencesResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPreferencesResponse _$NotificationPreferencesResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationPreferencesResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = NotificationPreferencesResponse(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => NotificationPreferenceResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationPreferencesResponseToJson(
  NotificationPreferencesResponse instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
