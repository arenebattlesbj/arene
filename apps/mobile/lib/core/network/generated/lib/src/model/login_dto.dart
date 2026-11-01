//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoginDto {
  /// Returns a new [LoginDto] instance.
  LoginDto({

    required  this.identifier,

    required  this.password,

    required  this.deviceKey,

     this.platform,

     this.deviceName,
  });

  @JsonKey(
    
    name: r'identifier',
    required: true,
    includeIfNull: false,
  )


  final String identifier;



  @JsonKey(
    
    name: r'password',
    required: true,
    includeIfNull: false,
  )


  final String password;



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


  final LoginDtoPlatformEnum? platform;



  @JsonKey(
    
    name: r'deviceName',
    required: false,
    includeIfNull: false,
  )


  final String? deviceName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoginDto &&
      other.identifier == identifier &&
      other.password == password &&
      other.deviceKey == deviceKey &&
      other.platform == platform &&
      other.deviceName == deviceName;

    @override
    int get hashCode =>
        identifier.hashCode +
        password.hashCode +
        deviceKey.hashCode +
        platform.hashCode +
        deviceName.hashCode;

  factory LoginDto.fromJson(Map<String, dynamic> json) => _$LoginDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LoginDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum LoginDtoPlatformEnum {
@JsonValue(r'android')
android(r'android'),
@JsonValue(r'ios')
ios(r'ios'),
@JsonValue(r'web')
web(r'web');

const LoginDtoPlatformEnum(this.value);

final String value;

@override
String toString() => value;
}


