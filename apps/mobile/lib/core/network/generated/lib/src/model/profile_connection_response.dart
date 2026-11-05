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

    required  this.avatarUrl,

    required  this.followers,

    required  this.isFollowing,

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
    
    name: r'avatarUrl',
    required: true,
    includeIfNull: true,
  )


  final String? avatarUrl;



          // minimum: 0
  @JsonKey(
    
    name: r'followers',
    required: true,
    includeIfNull: false,
  )


  final int followers;



  @JsonKey(
    
    name: r'isFollowing',
    required: true,
    includeIfNull: false,
  )


  final bool isFollowing;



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
      other.avatarUrl == avatarUrl &&
      other.followers == followers &&
      other.isFollowing == isFollowing &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        verified.hashCode +
        (avatarUrl == null ? 0 : avatarUrl.hashCode) +
        followers.hashCode +
        isFollowing.hashCode +
        createdAt.hashCode;

  factory ProfileConnectionResponse.fromJson(Map<String, dynamic> json) => _$ProfileConnectionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileConnectionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

