//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'register_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegisterDto {
  /// Returns a new [RegisterDto] instance.
  RegisterDto({

    required  this.email,

    required  this.password,

    required  this.pseudo,

     this.phone,

    required  this.deviceKey,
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
    
    name: r'pseudo',
    required: true,
    includeIfNull: false,
  )


  final String pseudo;



  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



  @JsonKey(
    
    name: r'deviceKey',
    required: true,
    includeIfNull: false,
  )


  final String deviceKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RegisterDto &&
      other.email == email &&
      other.password == password &&
      other.pseudo == pseudo &&
      other.phone == phone &&
      other.deviceKey == deviceKey;

    @override
    int get hashCode =>
        email.hashCode +
        password.hashCode +
        pseudo.hashCode +
        phone.hashCode +
        deviceKey.hashCode;

  factory RegisterDto.fromJson(Map<String, dynamic> json) => _$RegisterDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

