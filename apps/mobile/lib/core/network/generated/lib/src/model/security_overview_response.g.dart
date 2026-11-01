// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'security_overview_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SecurityOverviewResponseCWProxy {
  SecurityOverviewResponse email(String email);

  SecurityOverviewResponse emailVerified(bool emailVerified);

  SecurityOverviewResponse phone(String? phone);

  SecurityOverviewResponse hasPassword(bool hasPassword);

  SecurityOverviewResponse linkedProviders(
    List<SecurityOverviewResponseLinkedProvidersEnum> linkedProviders,
  );

  SecurityOverviewResponse twoFactorEnabled(bool twoFactorEnabled);

  SecurityOverviewResponse twoFactorRequired(bool twoFactorRequired);

  SecurityOverviewResponse devices(List<SecurityDeviceResponse> devices);

  SecurityOverviewResponse alerts(List<SecurityAlertResponse> alerts);

  SecurityOverviewResponse creatorVerification(
    CreatorVerificationStateResponse creatorVerification,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SecurityOverviewResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SecurityOverviewResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SecurityOverviewResponse call({
    String email,
    bool emailVerified,
    String? phone,
    bool hasPassword,
    List<SecurityOverviewResponseLinkedProvidersEnum> linkedProviders,
    bool twoFactorEnabled,
    bool twoFactorRequired,
    List<SecurityDeviceResponse> devices,
    List<SecurityAlertResponse> alerts,
    CreatorVerificationStateResponse creatorVerification,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSecurityOverviewResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSecurityOverviewResponse.copyWith.fieldName(...)`
class _$SecurityOverviewResponseCWProxyImpl
    implements _$SecurityOverviewResponseCWProxy {
  const _$SecurityOverviewResponseCWProxyImpl(this._value);

  final SecurityOverviewResponse _value;

  @override
  SecurityOverviewResponse email(String email) => this(email: email);

  @override
  SecurityOverviewResponse emailVerified(bool emailVerified) =>
      this(emailVerified: emailVerified);

  @override
  SecurityOverviewResponse phone(String? phone) => this(phone: phone);

  @override
  SecurityOverviewResponse hasPassword(bool hasPassword) =>
      this(hasPassword: hasPassword);

  @override
  SecurityOverviewResponse linkedProviders(
    List<SecurityOverviewResponseLinkedProvidersEnum> linkedProviders,
  ) => this(linkedProviders: linkedProviders);

  @override
  SecurityOverviewResponse twoFactorEnabled(bool twoFactorEnabled) =>
      this(twoFactorEnabled: twoFactorEnabled);

  @override
  SecurityOverviewResponse twoFactorRequired(bool twoFactorRequired) =>
      this(twoFactorRequired: twoFactorRequired);

  @override
  SecurityOverviewResponse devices(List<SecurityDeviceResponse> devices) =>
      this(devices: devices);

  @override
  SecurityOverviewResponse alerts(List<SecurityAlertResponse> alerts) =>
      this(alerts: alerts);

  @override
  SecurityOverviewResponse creatorVerification(
    CreatorVerificationStateResponse creatorVerification,
  ) => this(creatorVerification: creatorVerification);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SecurityOverviewResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SecurityOverviewResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SecurityOverviewResponse call({
    Object? email = const $CopyWithPlaceholder(),
    Object? emailVerified = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? hasPassword = const $CopyWithPlaceholder(),
    Object? linkedProviders = const $CopyWithPlaceholder(),
    Object? twoFactorEnabled = const $CopyWithPlaceholder(),
    Object? twoFactorRequired = const $CopyWithPlaceholder(),
    Object? devices = const $CopyWithPlaceholder(),
    Object? alerts = const $CopyWithPlaceholder(),
    Object? creatorVerification = const $CopyWithPlaceholder(),
  }) {
    return SecurityOverviewResponse(
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      emailVerified: emailVerified == const $CopyWithPlaceholder()
          ? _value.emailVerified
          // ignore: cast_nullable_to_non_nullable
          : emailVerified as bool,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      hasPassword: hasPassword == const $CopyWithPlaceholder()
          ? _value.hasPassword
          // ignore: cast_nullable_to_non_nullable
          : hasPassword as bool,
      linkedProviders: linkedProviders == const $CopyWithPlaceholder()
          ? _value.linkedProviders
          // ignore: cast_nullable_to_non_nullable
          : linkedProviders
                as List<SecurityOverviewResponseLinkedProvidersEnum>,
      twoFactorEnabled: twoFactorEnabled == const $CopyWithPlaceholder()
          ? _value.twoFactorEnabled
          // ignore: cast_nullable_to_non_nullable
          : twoFactorEnabled as bool,
      twoFactorRequired: twoFactorRequired == const $CopyWithPlaceholder()
          ? _value.twoFactorRequired
          // ignore: cast_nullable_to_non_nullable
          : twoFactorRequired as bool,
      devices: devices == const $CopyWithPlaceholder()
          ? _value.devices
          // ignore: cast_nullable_to_non_nullable
          : devices as List<SecurityDeviceResponse>,
      alerts: alerts == const $CopyWithPlaceholder()
          ? _value.alerts
          // ignore: cast_nullable_to_non_nullable
          : alerts as List<SecurityAlertResponse>,
      creatorVerification: creatorVerification == const $CopyWithPlaceholder()
          ? _value.creatorVerification
          // ignore: cast_nullable_to_non_nullable
          : creatorVerification as CreatorVerificationStateResponse,
    );
  }
}

extension $SecurityOverviewResponseCopyWith on SecurityOverviewResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSecurityOverviewResponse.copyWith(...)` or like so:`instanceOfSecurityOverviewResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SecurityOverviewResponseCWProxy get copyWith =>
      _$SecurityOverviewResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SecurityOverviewResponse _$SecurityOverviewResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SecurityOverviewResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'email',
      'emailVerified',
      'phone',
      'hasPassword',
      'linkedProviders',
      'twoFactorEnabled',
      'twoFactorRequired',
      'devices',
      'alerts',
      'creatorVerification',
    ],
  );
  final val = SecurityOverviewResponse(
    email: $checkedConvert('email', (v) => v as String),
    emailVerified: $checkedConvert('emailVerified', (v) => v as bool),
    phone: $checkedConvert('phone', (v) => v as String?),
    hasPassword: $checkedConvert('hasPassword', (v) => v as bool),
    linkedProviders: $checkedConvert(
      'linkedProviders',
      (v) => (v as List<dynamic>)
          .map(
            (e) => $enumDecode(
              _$SecurityOverviewResponseLinkedProvidersEnumEnumMap,
              e,
            ),
          )
          .toList(),
    ),
    twoFactorEnabled: $checkedConvert('twoFactorEnabled', (v) => v as bool),
    twoFactorRequired: $checkedConvert('twoFactorRequired', (v) => v as bool),
    devices: $checkedConvert(
      'devices',
      (v) => (v as List<dynamic>)
          .map(
            (e) => SecurityDeviceResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    alerts: $checkedConvert(
      'alerts',
      (v) => (v as List<dynamic>)
          .map((e) => SecurityAlertResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    creatorVerification: $checkedConvert(
      'creatorVerification',
      (v) =>
          CreatorVerificationStateResponse.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$SecurityOverviewResponseToJson(
  SecurityOverviewResponse instance,
) => <String, dynamic>{
  'email': instance.email,
  'emailVerified': instance.emailVerified,
  'phone': instance.phone,
  'hasPassword': instance.hasPassword,
  'linkedProviders': instance.linkedProviders
      .map((e) => _$SecurityOverviewResponseLinkedProvidersEnumEnumMap[e]!)
      .toList(),
  'twoFactorEnabled': instance.twoFactorEnabled,
  'twoFactorRequired': instance.twoFactorRequired,
  'devices': instance.devices.map((e) => e.toJson()).toList(),
  'alerts': instance.alerts.map((e) => e.toJson()).toList(),
  'creatorVerification': instance.creatorVerification.toJson(),
};

const _$SecurityOverviewResponseLinkedProvidersEnumEnumMap = {
  SecurityOverviewResponseLinkedProvidersEnum.google: 'google',
  SecurityOverviewResponseLinkedProvidersEnum.facebook: 'facebook',
};
