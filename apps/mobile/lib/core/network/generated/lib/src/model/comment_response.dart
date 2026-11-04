//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'comment_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CommentResponse {
  /// Returns a new [CommentResponse] instance.
  CommentResponse({

    required  this.id,

    required  this.postId,

    required  this.userId,

    required  this.authorName,

    required  this.isMine,

    required  this.body,

    required  this.status,

    required  this.avatarUrl,

    required  this.replyCount,

    required  this.likeCount,

    required  this.likedByMe,

    required  this.likedByPostAuthor,

    required  this.pinned,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'postId',
    required: true,
    includeIfNull: false,
  )


  final String postId;



  @JsonKey(
    
    name: r'userId',
    required: true,
    includeIfNull: false,
  )


  final String userId;



  @JsonKey(
    
    name: r'authorName',
    required: true,
    includeIfNull: false,
  )


  final String authorName;



  @JsonKey(
    
    name: r'isMine',
    required: true,
    includeIfNull: false,
  )


  final bool isMine;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final CommentResponseStatusEnum status;



  @JsonKey(
    
    name: r'avatarUrl',
    required: true,
    includeIfNull: true,
  )


  final String? avatarUrl;



          // minimum: 0
  @JsonKey(
    
    name: r'replyCount',
    required: true,
    includeIfNull: false,
  )


  final int replyCount;



          // minimum: 0
  @JsonKey(
    
    name: r'likeCount',
    required: true,
    includeIfNull: false,
  )


  final int likeCount;



  @JsonKey(
    
    name: r'likedByMe',
    required: true,
    includeIfNull: false,
  )


  final bool likedByMe;



  @JsonKey(
    
    name: r'likedByPostAuthor',
    required: true,
    includeIfNull: false,
  )


  final bool likedByPostAuthor;



  @JsonKey(
    
    name: r'pinned',
    required: true,
    includeIfNull: false,
  )


  final bool pinned;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CommentResponse &&
      other.id == id &&
      other.postId == postId &&
      other.userId == userId &&
      other.authorName == authorName &&
      other.isMine == isMine &&
      other.body == body &&
      other.status == status &&
      other.avatarUrl == avatarUrl &&
      other.replyCount == replyCount &&
      other.likeCount == likeCount &&
      other.likedByMe == likedByMe &&
      other.likedByPostAuthor == likedByPostAuthor &&
      other.pinned == pinned &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        postId.hashCode +
        userId.hashCode +
        authorName.hashCode +
        isMine.hashCode +
        body.hashCode +
        status.hashCode +
        (avatarUrl == null ? 0 : avatarUrl.hashCode) +
        replyCount.hashCode +
        likeCount.hashCode +
        likedByMe.hashCode +
        likedByPostAuthor.hashCode +
        pinned.hashCode +
        createdAt.hashCode;

  factory CommentResponse.fromJson(Map<String, dynamic> json) => _$CommentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CommentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CommentResponseStatusEnum {
@JsonValue(r'pending_moderation')
pendingModeration(r'pending_moderation'),
@JsonValue(r'published')
published(r'published'),
@JsonValue(r'rejected')
rejected(r'rejected'),
@JsonValue(r'withdrawn')
withdrawn(r'withdrawn');

const CommentResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


