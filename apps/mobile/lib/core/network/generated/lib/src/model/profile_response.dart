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

    required  this.campName,

    required  this.campColorId,

    required  this.verified,

    required  this.followers,

    required  this.following,

    required  this.publicationCount,

    required  this.duelCount,

    required  this.avatarUrl,

    required  this.coverUrl,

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
    
    name: r'campName',
    required: true,
    includeIfNull: true,
  )


  final String? campName;



  @JsonKey(
    
    name: r'campColorId',
    required: true,
    includeIfNull: true,
  )


  final ProfileResponseCampColorIdEnum? campColorId;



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



          // minimum: 0
  @JsonKey(
    
    name: r'publicationCount',
    required: true,
    includeIfNull: false,
  )


  final int publicationCount;



          // minimum: 0
  @JsonKey(
    
    name: r'duelCount',
    required: true,
    includeIfNull: false,
  )


  final int duelCount;



  @JsonKey(
    
    name: r'avatarUrl',
    required: true,
    includeIfNull: true,
  )


  final String? avatarUrl;



  @JsonKey(
    
    name: r'coverUrl',
    required: true,
    includeIfNull: true,
  )


  final String? coverUrl;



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
      other.campName == campName &&
      other.campColorId == campColorId &&
      other.verified == verified &&
      other.followers == followers &&
      other.following == following &&
      other.publicationCount == publicationCount &&
      other.duelCount == duelCount &&
      other.avatarUrl == avatarUrl &&
      other.coverUrl == coverUrl &&
      other.isFollowing == isFollowing &&
      other.tribe == tribe;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        createdAt.hashCode +
        (category == null ? 0 : category.hashCode) +
        (presentation == null ? 0 : presentation.hashCode) +
        (campName == null ? 0 : campName.hashCode) +
        (campColorId == null ? 0 : campColorId.hashCode) +
        verified.hashCode +
        followers.hashCode +
        following.hashCode +
        publicationCount.hashCode +
        duelCount.hashCode +
        (avatarUrl == null ? 0 : avatarUrl.hashCode) +
        (coverUrl == null ? 0 : coverUrl.hashCode) +
        isFollowing.hashCode +
        (tribe == null ? 0 : tribe.hashCode);

  factory ProfileResponse.fromJson(Map<String, dynamic> json) => _$ProfileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ProfileResponseCampColorIdEnum {
@JsonValue(r'lagoon')
lagoon(r'lagoon'),
@JsonValue(r'electric_blue')
electricBlue(r'electric_blue'),
@JsonValue(r'jade')
jade(r'jade'),
@JsonValue(r'violet')
violet(r'violet'),
@JsonValue(r'rose')
rose(r'rose'),
@JsonValue(r'coral')
coral(r'coral'),
@JsonValue(r'turquoise')
turquoise(r'turquoise'),
@JsonValue(r'citron')
citron(r'citron');

const ProfileResponseCampColorIdEnum(this.value);

final String value;

@override
String toString() => value;
}


