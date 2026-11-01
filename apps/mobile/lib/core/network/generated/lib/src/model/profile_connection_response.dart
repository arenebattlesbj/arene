//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'profile_connection_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProfileConnectionResponse {
  /// Returns a new [ProfileConnectionResponse] instance.
  ProfileConnectionResponse({

    required  this.id,

    required  this.name,

    required  this.verified,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'verified',
    required: true,
    includeIfNull: false,
  )


  final bool verified;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProfileConnectionResponse &&
      other.id == id &&
      other.name == name &&
      other.verified == verified &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        verified.hashCode +
        createdAt.hashCode;

  factory ProfileConnectionResponse.fromJson(Map<String, dynamic> json) => _$ProfileConnectionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileConnectionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

