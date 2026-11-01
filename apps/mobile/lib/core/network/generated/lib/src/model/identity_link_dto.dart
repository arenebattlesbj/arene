//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'identity_link_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IdentityLinkDto {
  /// Returns a new [IdentityLinkDto] instance.
  IdentityLinkDto({

     this.password,

     this.confirmationCode,

    required  this.token,
  });

  @JsonKey(
    
    name: r'password',
    required: false,
    includeIfNull: false,
  )


  final String? password;



  @JsonKey(
    
    name: r'confirmationCode',
    required: false,
    includeIfNull: false,
  )


  final String? confirmationCode;



  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;





    @override
    bool operator ==(Object other) => identical(this, other) || other is IdentityLinkDto &&
      other.password == password &&
      other.confirmationCode == confirmationCode &&
      other.token == token;

    @override
    int get hashCode =>
        password.hashCode +
        confirmationCode.hashCode +
        token.hashCode;

  factory IdentityLinkDto.fromJson(Map<String, dynamic> json) => _$IdentityLinkDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IdentityLinkDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

