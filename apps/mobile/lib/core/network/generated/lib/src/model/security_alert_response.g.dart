// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'security_alert_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SecurityAlertResponseCWProxy {
  SecurityAlertResponse id(String id);

  SecurityAlertResponse deviceName(String deviceName);

  SecurityAlertResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SecurityAlertResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SecurityAlertResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SecurityAlertResponse call({
    String id,
    String deviceName,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSecurityAlertResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSecurityAlertResponse.copyWith.fieldName(...)`
class _$SecurityAlertResponseCWProxyImpl
    implements _$SecurityAlertResponseCWProxy {
  const _$SecurityAlertResponseCWProxyImpl(this._value);

  final SecurityAlertResponse _value;

  @override
  SecurityAlertResponse id(String id) => this(id: id);

  @override
  SecurityAlertResponse deviceName(String deviceName) =>
      this(deviceName: deviceName);

  @override
  SecurityAlertResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SecurityAlertResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SecurityAlertResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SecurityAlertResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? deviceName = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return SecurityAlertResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $SecurityAlertResponseCopyWith on SecurityAlertResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSecurityAlertResponse.copyWith(...)` or like so:`instanceOfSecurityAlertResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SecurityAlertResponseCWProxy get copyWith =>
      _$SecurityAlertResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SecurityAlertResponse _$SecurityAlertResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SecurityAlertResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'deviceName', 'createdAt']);
  final val = SecurityAlertResponse(
    id: $checkedConvert('id', (v) => v as String),
    deviceName: $checkedConvert('deviceName', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$SecurityAlertResponseToJson(
  SecurityAlertResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'deviceName': instance.deviceName,
  'createdAt': instance.createdAt.toIso8601String(),
};
