//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'media_status_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MediaStatusResponse {
  /// Returns a new [MediaStatusResponse] instance.
  MediaStatusResponse({

    required  this.mediaId,

    required  this.status,

    required  this.mediaType,

    required  this.width,

    required  this.height,

    required  this.durationSeconds,

    required  this.rejectionReason,

     this.variants,
  });

  @JsonKey(
    
    name: r'mediaId',
    required: true,
    includeIfNull: false,
  )


  final String mediaId;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final MediaStatusResponseStatusEnum status;



  @JsonKey(
    
    name: r'mediaType',
    required: true,
    includeIfNull: false,
  )


  final MediaStatusResponseMediaTypeEnum mediaType;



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
    
    name: r'durationSeconds',
    required: true,
    includeIfNull: true,
  )


  final num? durationSeconds;



  @JsonKey(
    
    name: r'rejectionReason',
    required: true,
    includeIfNull: true,
  )


  final String? rejectionReason;



  @JsonKey(
    
    name: r'variants',
    required: false,
    includeIfNull: false,
  )


  final Map<String, String>? variants;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MediaStatusResponse &&
      other.mediaId == mediaId &&
      other.status == status &&
      other.mediaType == mediaType &&
      other.width == width &&
      other.height == height &&
      other.durationSeconds == durationSeconds &&
      other.rejectionReason == rejectionReason &&
      other.variants == variants;

    @override
    int get hashCode =>
        mediaId.hashCode +
        status.hashCode +
        mediaType.hashCode +
        (width == null ? 0 : width.hashCode) +
        (height == null ? 0 : height.hashCode) +
        (durationSeconds == null ? 0 : durationSeconds.hashCode) +
        (rejectionReason == null ? 0 : rejectionReason.hashCode) +
        variants.hashCode;

  factory MediaStatusResponse.fromJson(Map<String, dynamic> json) => _$MediaStatusResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MediaStatusResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MediaStatusResponseStatusEnum {
@JsonValue(r'uploading')
uploading(r'uploading'),
@JsonValue(r'queued')
queued(r'queued'),
@JsonValue(r'processing')
processing(r'processing'),
@JsonValue(r'pending_moderation')
pendingModeration(r'pending_moderation'),
@JsonValue(r'ready')
ready(r'ready'),
@JsonValue(r'rejected')
rejected(r'rejected'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'expired')
expired(r'expired');

const MediaStatusResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MediaStatusResponseMediaTypeEnum {
@JsonValue(r'image')
image(r'image'),
@JsonValue(r'video')
video(r'video');

const MediaStatusResponseMediaTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


