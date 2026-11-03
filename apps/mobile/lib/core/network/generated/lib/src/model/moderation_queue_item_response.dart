//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'moderation_queue_item_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModerationQueueItemResponse {
  /// Returns a new [ModerationQueueItemResponse] instance.
  ModerationQueueItemResponse({

    required  this.id,

    required  this.mediaType,

    required  this.durationSeconds,

    required  this.width,

    required  this.height,

    required  this.createdAt,

    required  this.authorPseudo,

    required  this.authorVerified,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'mediaType',
    required: true,
    includeIfNull: false,
  )


  final ModerationQueueItemResponseMediaTypeEnum mediaType;



  @JsonKey(
    
    name: r'durationSeconds',
    required: true,
    includeIfNull: true,
  )


  final num? durationSeconds;



  @JsonKey(
    
    name: r'width',
    required: true,
    includeIfNull: true,
  )


  final int? width;



  @JsonKey(
    
    name: r'height',
    required: true,
    includeIfNull: true,
  )


  final int? height;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'authorPseudo',
    required: true,
    includeIfNull: false,
  )


  final String authorPseudo;



  @JsonKey(
    
    name: r'authorVerified',
    required: true,
    includeIfNull: false,
  )


  final bool authorVerified;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ModerationQueueItemResponse &&
      other.id == id &&
      other.mediaType == mediaType &&
      other.durationSeconds == durationSeconds &&
      other.width == width &&
      other.height == height &&
      other.createdAt == createdAt &&
      other.authorPseudo == authorPseudo &&
      other.authorVerified == authorVerified;

    @override
    int get hashCode =>
        id.hashCode +
        mediaType.hashCode +
        (durationSeconds == null ? 0 : durationSeconds.hashCode) +
        (width == null ? 0 : width.hashCode) +
        (height == null ? 0 : height.hashCode) +
        createdAt.hashCode +
        authorPseudo.hashCode +
        authorVerified.hashCode;

  factory ModerationQueueItemResponse.fromJson(Map<String, dynamic> json) => _$ModerationQueueItemResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModerationQueueItemResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ModerationQueueItemResponseMediaTypeEnum {
@JsonValue(r'image')
image(r'image'),
@JsonValue(r'video')
video(r'video');

const ModerationQueueItemResponseMediaTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


