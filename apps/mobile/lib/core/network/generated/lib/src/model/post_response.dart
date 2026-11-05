//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/media_variant_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'post_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PostResponse {
  /// Returns a new [PostResponse] instance.
  PostResponse({

    required  this.id,

    required  this.ownerId,

    required  this.ownerName,

    required  this.ownerAvatarUrl,

    required  this.ownerFollowed,

    required  this.ownerVerified,

    required  this.isMine,

    required  this.body,

    required  this.kind,

    required  this.visibility,

    required  this.status,

    required  this.createdAt,

    required  this.media,

    required  this.likeCount,

    required  this.commentCount,

    required  this.liked,

    required  this.saved,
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
    
    name: r'ownerFollowed',
    required: true,
    includeIfNull: false,
  )


  final bool ownerFollowed;



  @JsonKey(
    
    name: r'ownerVerified',
    required: true,
    includeIfNull: false,
  )


  final bool ownerVerified;



  @JsonKey(
    
    name: r'isMine',
    required: true,
    includeIfNull: false,
  )


  final bool isMine;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: true,
  )


  final String? body;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final PostResponseKindEnum kind;



  @JsonKey(
    
    name: r'visibility',
    required: true,
    includeIfNull: false,
  )


  final PostResponseVisibilityEnum visibility;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final PostResponseStatusEnum status;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'media',
    required: true,
    includeIfNull: false,
  )


  final List<MediaVariantResponse> media;



          // minimum: 0
  @JsonKey(
    
    name: r'likeCount',
    required: true,
    includeIfNull: false,
  )


  final int likeCount;



          // minimum: 0
  @JsonKey(
    
    name: r'commentCount',
    required: true,
    includeIfNull: false,
  )


  final int commentCount;



  @JsonKey(
    
    name: r'liked',
    required: true,
    includeIfNull: false,
  )


  final bool liked;



  @JsonKey(
    
    name: r'saved',
    required: true,
    includeIfNull: false,
  )


  final bool saved;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PostResponse &&
      other.id == id &&
      other.ownerId == ownerId &&
      other.ownerName == ownerName &&
      other.ownerAvatarUrl == ownerAvatarUrl &&
      other.ownerFollowed == ownerFollowed &&
      other.ownerVerified == ownerVerified &&
      other.isMine == isMine &&
      other.body == body &&
      other.kind == kind &&
      other.visibility == visibility &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.media == media &&
      other.likeCount == likeCount &&
      other.commentCount == commentCount &&
      other.liked == liked &&
      other.saved == saved;

    @override
    int get hashCode =>
        id.hashCode +
        ownerId.hashCode +
        ownerName.hashCode +
        (ownerAvatarUrl == null ? 0 : ownerAvatarUrl.hashCode) +
        ownerFollowed.hashCode +
        ownerVerified.hashCode +
        isMine.hashCode +
        (body == null ? 0 : body.hashCode) +
        kind.hashCode +
        visibility.hashCode +
        status.hashCode +
        createdAt.hashCode +
        media.hashCode +
        likeCount.hashCode +
        commentCount.hashCode +
        liked.hashCode +
        saved.hashCode;

  factory PostResponse.fromJson(Map<String, dynamic> json) => _$PostResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PostResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PostResponseKindEnum {
@JsonValue(r'normal')
normal(r'normal'),
@JsonValue(r'avatar_update')
avatarUpdate(r'avatar_update'),
@JsonValue(r'cover_update')
coverUpdate(r'cover_update');

const PostResponseKindEnum(this.value);

final String value;

@override
String toString() => value;
}


enum PostResponseVisibilityEnum {
@JsonValue(r'public')
public(r'public'),
@JsonValue(r'followers')
followers(r'followers');

const PostResponseVisibilityEnum(this.value);

final String value;

@override
String toString() => value;
}


enum PostResponseStatusEnum {
@JsonValue(r'pending_moderation')
pendingModeration(r'pending_moderation'),
@JsonValue(r'published')
published(r'published'),
@JsonValue(r'rejected')
rejected(r'rejected'),
@JsonValue(r'withdrawn')
withdrawn(r'withdrawn');

const PostResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


