//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/security_alert_response.dart';
import 'package:arene_api_client/src/model/security_device_response.dart';
import 'package:arene_api_client/src/model/creator_verification_state_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'security_overview_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SecurityOverviewResponse {
  /// Returns a new [SecurityOverviewResponse] instance.
  SecurityOverviewResponse({

    required  this.email,

    required  this.emailVerified,

    required  this.phone,

    required  this.hasPassword,

    required  this.linkedProviders,

    required  this.twoFactorEnabled,

    required  this.twoFactorRequired,

    required  this.devices,

    required  this.alerts,

    required  this.creatorVerification,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'emailVerified',
    required: true,
    includeIfNull: false,
  )


  final bool emailVerified;



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: true,
  )


  final String? phone;



  @JsonKey(
    
    name: r'hasPassword',
    required: true,
    includeIfNull: false,
  )


  final bool hasPassword;



  @JsonKey(
    
    name: r'linkedProviders',
    required: true,
    includeIfNull: false,
  )


  final List<SecurityOverviewResponseLinkedProvidersEnum> linkedProviders;



  @JsonKey(
    
    name: r'twoFactorEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool twoFactorEnabled;



  @JsonKey(
    
    name: r'twoFactorRequired',
    required: true,
    includeIfNull: false,
  )


  final bool twoFactorRequired;



  @JsonKey(
    
    name: r'devices',
    required: true,
    includeIfNull: false,
  )


  final List<SecurityDeviceResponse> devices;



  @JsonKey(
    
    name: r'alerts',
    required: true,
    includeIfNull: false,
  )


  final List<SecurityAlertResponse> alerts;



  @JsonKey(
    
    name: r'creatorVerification',
    required: true,
    includeIfNull: false,
  )


  final CreatorVerificationStateResponse creatorVerification;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SecurityOverviewResponse &&
      other.email == email &&
      other.emailVerified == emailVerified &&
      other.phone == phone &&
      other.hasPassword == hasPassword &&
      other.linkedProviders == linkedProviders &&
      other.twoFactorEnabled == twoFactorEnabled &&
      other.twoFactorRequired == twoFactorRequired &&
      other.devices == devices &&
      other.alerts == alerts &&
      other.creatorVerification == creatorVerification;

    @override
    int get hashCode =>
        email.hashCode +
        emailVerified.hashCode +
        (phone == null ? 0 : phone.hashCode) +
        hasPassword.hashCode +
        linkedProviders.hashCode +
        twoFactorEnabled.hashCode +
        twoFactorRequired.hashCode +
        devices.hashCode +
        alerts.hashCode +
        creatorVerification.hashCode;

  factory SecurityOverviewResponse.fromJson(Map<String, dynamic> json) => _$SecurityOverviewResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SecurityOverviewResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum SecurityOverviewResponseLinkedProvidersEnum {
@JsonValue(r'google')
google(r'google'),
@JsonValue(r'facebook')
facebook(r'facebook');

const SecurityOverviewResponseLinkedProvidersEnum(this.value);

final String value;

@override
String toString() => value;
}


