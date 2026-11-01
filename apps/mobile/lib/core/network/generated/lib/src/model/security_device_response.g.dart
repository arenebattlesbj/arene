// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'security_device_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SecurityDeviceResponseCWProxy {
  SecurityDeviceResponse id(String id);

  SecurityDeviceResponse name(String name);

  SecurityDeviceResponse platform(String platform);

  SecurityDeviceResponse firstSeenAt(DateTime firstSeenAt);

  SecurityDeviceResponse lastSeenAt(DateTime lastSeenAt);

  SecurityDeviceResponse current(bool current);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SecurityDeviceResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SecurityDeviceResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SecurityDeviceResponse call({
    String id,
    String name,
    String platform,
    DateTime firstSeenAt,
    DateTime lastSeenAt,
    bool current,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSecurityDeviceResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSecurityDeviceResponse.copyWith.fieldName(...)`
class _$SecurityDeviceResponseCWProxyImpl
    implements _$SecurityDeviceResponseCWProxy {
  const _$SecurityDeviceResponseCWProxyImpl(this._value);

  final SecurityDeviceResponse _value;

  @override
  SecurityDeviceResponse id(String id) => this(id: id);

  @override
  SecurityDeviceResponse name(String name) => this(name: name);

  @override
  SecurityDeviceResponse platform(String platform) => this(platform: platform);

  @override
  SecurityDeviceResponse firstSeenAt(DateTime firstSeenAt) =>
      this(firstSeenAt: firstSeenAt);

  @override
  SecurityDeviceResponse lastSeenAt(DateTime lastSeenAt) =>
      this(lastSeenAt: lastSeenAt);

  @override
  SecurityDeviceResponse current(bool current) => this(current: current);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SecurityDeviceResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SecurityDeviceResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SecurityDeviceResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? firstSeenAt = const $CopyWithPlaceholder(),
    Object? lastSeenAt = const $CopyWithPlaceholder(),
    Object? current = const $CopyWithPlaceholder(),
  }) {
    return SecurityDeviceResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      platform: platform == const $CopyWithPlaceholder()
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as String,
      firstSeenAt: firstSeenAt == const $CopyWithPlaceholder()
          ? _value.firstSeenAt
          // ignore: cast_nullable_to_non_nullable
          : firstSeenAt as DateTime,
      lastSeenAt: lastSeenAt == const $CopyWithPlaceholder()
          ? _value.lastSeenAt
          // ignore: cast_nullable_to_non_nullable
          : lastSeenAt as DateTime,
      current: current == const $CopyWithPlaceholder()
          ? _value.current
          // ignore: cast_nullable_to_non_nullable
          : current as bool,
    );
  }
}

extension $SecurityDeviceResponseCopyWith on SecurityDeviceResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSecurityDeviceResponse.copyWith(...)` or like so:`instanceOfSecurityDeviceResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SecurityDeviceResponseCWProxy get copyWith =>
      _$SecurityDeviceResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SecurityDeviceResponse _$SecurityDeviceResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SecurityDeviceResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'platform',
      'firstSeenAt',
      'lastSeenAt',
      'current',
    ],
  );
  final val = SecurityDeviceResponse(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    platform: $checkedConvert('platform', (v) => v as String),
    firstSeenAt: $checkedConvert(
      'firstSeenAt',
      (v) => DateTime.parse(v as String),
    ),
    lastSeenAt: $checkedConvert(
      'lastSeenAt',
      (v) => DateTime.parse(v as String),
    ),
    current: $checkedConvert('current', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SecurityDeviceResponseToJson(
  SecurityDeviceResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'platform': instance.platform,
  'firstSeenAt': instance.firstSeenAt.toIso8601String(),
  'lastSeenAt': instance.lastSeenAt.toIso8601String(),
  'current': instance.current,
};
