//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'me_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MeResponse {
  /// Returns a new [MeResponse] instance.
  MeResponse({

    required  this.id,

    required  this.email,

    required  this.emailVerifiedAt,

    required  this.pseudo,

    required  this.phone,

    required  this.createdAt,

    required  this.roles,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'emailVerifiedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime emailVerifiedAt;



  @JsonKey(
    
    name: r'pseudo',
    required: true,
    includeIfNull: false,
  )


  final String pseudo;



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: true,
  )


  final String? phone;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'roles',
    required: true,
    includeIfNull: false,
  )


  final List<MeResponseRolesEnum> roles;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MeResponse &&
      other.id == id &&
      other.email == email &&
      other.emailVerifiedAt == emailVerifiedAt &&
      other.pseudo == pseudo &&
      other.phone == phone &&
      other.createdAt == createdAt &&
      other.roles == roles;

    @override
    int get hashCode =>
        id.hashCode +
        email.hashCode +
        emailVerifiedAt.hashCode +
        pseudo.hashCode +
        (phone == null ? 0 : phone.hashCode) +
        createdAt.hashCode +
        roles.hashCode;

  factory MeResponse.fromJson(Map<String, dynamic> json) => _$MeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MeResponseRolesEnum {
@JsonValue(r'membre')
membre(r'membre'),
@JsonValue(r'createur_verifie')
createurVerifie(r'createur_verifie'),
@JsonValue(r'regie')
regie(r'regie'),
@JsonValue(r'admin')
admin(r'admin');

const MeResponseRolesEnum(this.value);

final String value;

@override
String toString() => value;
}


