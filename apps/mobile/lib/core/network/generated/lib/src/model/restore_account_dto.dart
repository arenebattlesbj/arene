//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'restore_account_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RestoreAccountDto {
  /// Returns a new [RestoreAccountDto] instance.
  RestoreAccountDto({

    required  this.email,

    required  this.password,

    required  this.deviceKey,

     this.platform,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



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


  final RestoreAccountDtoPlatformEnum? platform;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RestoreAccountDto &&
      other.email == email &&
      other.password == password &&
      other.deviceKey == deviceKey &&
      other.platform == platform;

    @override
    int get hashCode =>
        email.hashCode +
        password.hashCode +
        deviceKey.hashCode +
        platform.hashCode;

  factory RestoreAccountDto.fromJson(Map<String, dynamic> json) => _$RestoreAccountDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RestoreAccountDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RestoreAccountDtoPlatformEnum {
@JsonValue(r'android')
android(r'android'),
@JsonValue(r'ios')
ios(r'ios'),
@JsonValue(r'web')
web(r'web');

const RestoreAccountDtoPlatformEnum(this.value);

final String value;

@override
String toString() => value;
}


