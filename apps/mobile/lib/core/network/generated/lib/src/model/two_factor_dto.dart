//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'two_factor_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TwoFactorDto {
  /// Returns a new [TwoFactorDto] instance.
  TwoFactorDto({

     this.password,

     this.confirmationCode,

    required  this.enabled,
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
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TwoFactorDto &&
      other.password == password &&
      other.confirmationCode == confirmationCode &&
      other.enabled == enabled;

    @override
    int get hashCode =>
        password.hashCode +
        confirmationCode.hashCode +
        enabled.hashCode;

  factory TwoFactorDto.fromJson(Map<String, dynamic> json) => _$TwoFactorDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TwoFactorDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

