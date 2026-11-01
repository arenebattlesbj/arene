//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'password_change_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasswordChangeDto {
  /// Returns a new [PasswordChangeDto] instance.
  PasswordChangeDto({

     this.password,

     this.confirmationCode,

    required  this.newPassword,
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
    
    name: r'newPassword',
    required: true,
    includeIfNull: false,
  )


  final String newPassword;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasswordChangeDto &&
      other.password == password &&
      other.confirmationCode == confirmationCode &&
      other.newPassword == newPassword;

    @override
    int get hashCode =>
        password.hashCode +
        confirmationCode.hashCode +
        newPassword.hashCode;

  factory PasswordChangeDto.fromJson(Map<String, dynamic> json) => _$PasswordChangeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PasswordChangeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

