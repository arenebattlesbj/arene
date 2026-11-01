//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'moderation_preview_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModerationPreviewResponse {
  /// Returns a new [ModerationPreviewResponse] instance.
  ModerationPreviewResponse({

    required  this.mediaId,

    required  this.mediaType,

    required  this.previewUrl,
  });

  @JsonKey(
    
    name: r'mediaId',
    required: true,
    includeIfNull: false,
  )


  final String mediaId;



  @JsonKey(
    
    name: r'mediaType',
    required: true,
    includeIfNull: false,
  )


  final ModerationPreviewResponseMediaTypeEnum mediaType;



  @JsonKey(
    
    name: r'previewUrl',
    required: true,
    includeIfNull: false,
  )


  final String previewUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ModerationPreviewResponse &&
      other.mediaId == mediaId &&
      other.mediaType == mediaType &&
      other.previewUrl == previewUrl;

    @override
    int get hashCode =>
        mediaId.hashCode +
        mediaType.hashCode +
        previewUrl.hashCode;

  factory ModerationPreviewResponse.fromJson(Map<String, dynamic> json) => _$ModerationPreviewResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModerationPreviewResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ModerationPreviewResponseMediaTypeEnum {
@JsonValue(r'image')
image(r'image'),
@JsonValue(r'video')
video(r'video');

const ModerationPreviewResponseMediaTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


