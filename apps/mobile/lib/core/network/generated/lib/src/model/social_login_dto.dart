//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'social_login_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SocialLoginDto {
  /// Returns a new [SocialLoginDto] instance.
  SocialLoginDto({

    required  this.token,

    required  this.deviceKey,

     this.platform,

     this.deviceName,
  });

  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;



  @JsonKey(
    
    name: r'deviceKey',
    required: true,
    includeIfNull: false,
  )


  final String deviceKey;



  @JsonKey(
    
    name: r'platform',
    required: false,
    includeIfNull: false,
  )


  final SocialLoginDtoPlatformEnum? platform;



  @JsonKey(
    
    name: r'deviceName',
    required: false,
    includeIfNull: false,
  )


  final String? deviceName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SocialLoginDto &&
      other.token == token &&
      other.deviceKey == deviceKey &&
      other.platform == platform &&
      other.deviceName == deviceName;

    @override
    int get hashCode =>
        token.hashCode +
        deviceKey.hashCode +
        platform.hashCode +
        deviceName.hashCode;

  factory SocialLoginDto.fromJson(Map<String, dynamic> json) => _$SocialLoginDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SocialLoginDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum SocialLoginDtoPlatformEnum {
@JsonValue(r'android')
android(r'android'),
@JsonValue(r'ios')
ios(r'ios'),
@JsonValue(r'web')
web(r'web');

const SocialLoginDtoPlatformEnum(this.value);

final String value;

@override
String toString() => value;
}


