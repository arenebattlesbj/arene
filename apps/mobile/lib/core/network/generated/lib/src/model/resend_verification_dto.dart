//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resend_verification_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResendVerificationDto {
  /// Returns a new [ResendVerificationDto] instance.
  ResendVerificationDto({

    required  this.email,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ResendVerificationDto &&
      other.email == email;

    @override
    int get hashCode =>
        email.hashCode;

  factory ResendVerificationDto.fromJson(Map<String, dynamic> json) => _$ResendVerificationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ResendVerificationDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

