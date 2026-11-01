//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'reauthentication_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReauthenticationDto {
  /// Returns a new [ReauthenticationDto] instance.
  ReauthenticationDto({

     this.password,

     this.confirmationCode,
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





    @override
    bool operator ==(Object other) => identical(this, other) || other is ReauthenticationDto &&
      other.password == password &&
      other.confirmationCode == confirmationCode;

    @override
    int get hashCode =>
        password.hashCode +
        confirmationCode.hashCode;

  factory ReauthenticationDto.fromJson(Map<String, dynamic> json) => _$ReauthenticationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ReauthenticationDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

