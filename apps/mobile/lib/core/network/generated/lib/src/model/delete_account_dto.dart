//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delete_account_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteAccountDto {
  /// Returns a new [DeleteAccountDto] instance.
  DeleteAccountDto({

     this.password,

     this.confirmationCode,

    required  this.pseudo,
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
    
    name: r'pseudo',
    required: true,
    includeIfNull: false,
  )


  final String pseudo;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteAccountDto &&
      other.password == password &&
      other.confirmationCode == confirmationCode &&
      other.pseudo == pseudo;

    @override
    int get hashCode =>
        password.hashCode +
        confirmationCode.hashCode +
        pseudo.hashCode;

  factory DeleteAccountDto.fromJson(Map<String, dynamic> json) => _$DeleteAccountDtoFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteAccountDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

