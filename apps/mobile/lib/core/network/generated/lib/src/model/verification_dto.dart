//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'verification_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VerificationDto {
  /// Returns a new [VerificationDto] instance.
  VerificationDto({

    required  this.email,

    required  this.code,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VerificationDto &&
      other.email == email &&
      other.code == code;

    @override
    int get hashCode =>
        email.hashCode +
        code.hashCode;

  factory VerificationDto.fromJson(Map<String, dynamic> json) => _$VerificationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VerificationDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

