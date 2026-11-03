//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/media_variant_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'story_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StoryResponse {
  /// Returns a new [StoryResponse] instance.
  StoryResponse({

    required  this.id,

    required  this.ownerId,

    required  this.ownerName,

    required  this.ownerAvatarUrl,

    required  this.isMine,

    required  this.visibility,

    required  this.status,

    required  this.createdAt,

    required  this.expiresAt,

    required  this.media,

    required  this.viewed,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'ownerId',
    required: true,
    includeIfNull: false,
  )


  final String ownerId;



  @JsonKey(
    
    name: r'ownerName',
    required: true,
    includeIfNull: false,
  )


  final String ownerName;



  @JsonKey(
    
    name: r'ownerAvatarUrl',
    required: true,
    includeIfNull: true,
  )


  final String? ownerAvatarUrl;



  @JsonKey(
    
    name: r'isMine',
    required: true,
    includeIfNull: false,
  )


  final bool isMine;



  @JsonKey(
    
    name: r'visibility',
    required: true,
    includeIfNull: false,
  )


  final StoryResponseVisibilityEnum visibility;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final StoryResponseStatusEnum status;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'expiresAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime expiresAt;



  @JsonKey(
    
    name: r'media',
    required: true,
    includeIfNull: false,
  )


  final List<MediaVariantResponse> media;



  @JsonKey(
    
    name: r'viewed',
    required: true,
    includeIfNull: false,
  )


  final bool viewed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StoryResponse &&
      other.id == id &&
      other.ownerId == ownerId &&
      other.ownerName == ownerName &&
      other.ownerAvatarUrl == ownerAvatarUrl &&
      other.isMine == isMine &&
      other.visibility == visibility &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.expiresAt == expiresAt &&
      other.media == media &&
      other.viewed == viewed;

    @override
    int get hashCode =>
        id.hashCode +
        ownerId.hashCode +
        ownerName.hashCode +
        (ownerAvatarUrl == null ? 0 : ownerAvatarUrl.hashCode) +
        isMine.hashCode +
        visibility.hashCode +
        status.hashCode +
        createdAt.hashCode +
        expiresAt.hashCode +
        media.hashCode +
        viewed.hashCode;

  factory StoryResponse.fromJson(Map<String, dynamic> json) => _$StoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$StoryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum StoryResponseVisibilityEnum {
@JsonValue(r'public')
public(r'public'),
@JsonValue(r'followers')
followers(r'followers');

const StoryResponseVisibilityEnum(this.value);

final String value;

@override
String toString() => value;
}


enum StoryResponseStatusEnum {
@JsonValue(r'pending_moderation')
pendingModeration(r'pending_moderation'),
@JsonValue(r'published')
published(r'published'),
@JsonValue(r'rejected')
rejected(r'rejected'),
@JsonValue(r'withdrawn')
withdrawn(r'withdrawn');

const StoryResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


