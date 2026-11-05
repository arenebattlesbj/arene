//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationResponse {
  /// Returns a new [NotificationResponse] instance.
  NotificationResponse({

    required  this.id,

    required  this.category,

    required  this.title,

    required  this.body,

    required  this.routeType,

    required  this.routeId,

    required  this.createdAt,

    required  this.readAt,

    required  this.sourceUserName,

    required  this.sourceAvatarUrl,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final NotificationResponseCategoryEnum category;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'routeType',
    required: true,
    includeIfNull: false,
  )


  final String routeType;



  @JsonKey(
    
    name: r'routeId',
    required: true,
    includeIfNull: false,
  )


  final String routeId;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'readAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? readAt;



  @JsonKey(
    
    name: r'sourceUserName',
    required: true,
    includeIfNull: true,
  )


  final String? sourceUserName;



  @JsonKey(
    
    name: r'sourceAvatarUrl',
    required: true,
    includeIfNull: true,
  )


  final String? sourceAvatarUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationResponse &&
      other.id == id &&
      other.category == category &&
      other.title == title &&
      other.body == body &&
      other.routeType == routeType &&
      other.routeId == routeId &&
      other.createdAt == createdAt &&
      other.readAt == readAt &&
      other.sourceUserName == sourceUserName &&
      other.sourceAvatarUrl == sourceAvatarUrl;

    @override
    int get hashCode =>
        id.hashCode +
        category.hashCode +
        title.hashCode +
        body.hashCode +
        routeType.hashCode +
        routeId.hashCode +
        createdAt.hashCode +
        (readAt == null ? 0 : readAt.hashCode) +
        (sourceUserName == null ? 0 : sourceUserName.hashCode) +
        (sourceAvatarUrl == null ? 0 : sourceAvatarUrl.hashCode);

  factory NotificationResponse.fromJson(Map<String, dynamic> json) => _$NotificationResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum NotificationResponseCategoryEnum {
@JsonValue(r'duel_verdict')
duelVerdict(r'duel_verdict'),
@JsonValue(r'decisive_vote')
decisiveVote(r'decisive_vote'),
@JsonValue(r'badge')
badge(r'badge'),
@JsonValue(r'challenge')
challenge(r'challenge'),
@JsonValue(r'follow')
follow(r'follow'),
@JsonValue(r'comment')
comment(r'comment'),
@JsonValue(r'live')
live(r'live'),
@JsonValue(r'moderation')
moderation(r'moderation');

const NotificationResponseCategoryEnum(this.value);

final String value;

@override
String toString() => value;
}


