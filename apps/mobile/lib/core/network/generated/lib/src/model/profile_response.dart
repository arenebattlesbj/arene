//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/profile_response_tribe.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'profile_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProfileResponse {
  /// Returns a new [ProfileResponse] instance.
  ProfileResponse({

    required  this.id,

    required  this.name,

    required  this.createdAt,

    required  this.category,

    required  this.presentation,

    required  this.verified,

    required  this.followers,

    required  this.following,

    required  this.isFollowing,

    required  this.tribe,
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
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: true,
  )


  final String? category;



  @JsonKey(
    
    name: r'presentation',
    required: true,
    includeIfNull: true,
  )


  final String? presentation;



  @JsonKey(
    
    name: r'verified',
    required: true,
    includeIfNull: false,
  )


  final bool verified;



          // minimum: 0
  @JsonKey(
    
    name: r'followers',
    required: true,
    includeIfNull: false,
  )


  final int followers;



          // minimum: 0
  @JsonKey(
    
    name: r'following',
    required: true,
    includeIfNull: false,
  )


  final int following;



  @JsonKey(
    
    name: r'isFollowing',
    required: true,
    includeIfNull: false,
  )


  final bool isFollowing;



  @JsonKey(
    
    name: r'tribe',
    required: true,
    includeIfNull: true,
  )


  final ProfileResponseTribe? tribe;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProfileResponse &&
      other.id == id &&
      other.name == name &&
      other.createdAt == createdAt &&
      other.category == category &&
      other.presentation == presentation &&
      other.verified == verified &&
      other.followers == followers &&
      other.following == following &&
      other.isFollowing == isFollowing &&
      other.tribe == tribe;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        createdAt.hashCode +
        (category == null ? 0 : category.hashCode) +
        (presentation == null ? 0 : presentation.hashCode) +
        verified.hashCode +
        followers.hashCode +
        following.hashCode +
        isFollowing.hashCode +
        (tribe == null ? 0 : tribe.hashCode);

  factory ProfileResponse.fromJson(Map<String, dynamic> json) => _$ProfileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

