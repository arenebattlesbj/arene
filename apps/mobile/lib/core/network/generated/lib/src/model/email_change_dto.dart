//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'email_change_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmailChangeDto {
  /// Returns a new [EmailChangeDto] instance.
  EmailChangeDto({

     this.password,

     this.confirmationCode,

    required  this.email,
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
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmailChangeDto &&
      other.password == password &&
      other.confirmationCode == confirmationCode &&
      other.email == email;

    @override
    int get hashCode =>
        password.hashCode +
        confirmationCode.hashCode +
        email.hashCode;

  factory EmailChangeDto.fromJson(Map<String, dynamic> json) => _$EmailChangeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$EmailChangeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

