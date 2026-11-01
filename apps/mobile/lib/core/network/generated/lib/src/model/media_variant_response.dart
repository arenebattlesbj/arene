//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'media_variant_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MediaVariantResponse {
  /// Returns a new [MediaVariantResponse] instance.
  MediaVariantResponse({

    required  this.mediaId,

    required  this.mediaType,

    required  this.width,

    required  this.height,

    required  this.durationSeconds,

    required  this.variants,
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


  final MediaVariantResponseMediaTypeEnum mediaType;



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
    
    name: r'variants',
    required: true,
    includeIfNull: false,
  )


  final Map<String, String> variants;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MediaVariantResponse &&
      other.mediaId == mediaId &&
      other.mediaType == mediaType &&
      other.width == width &&
      other.height == height &&
      other.durationSeconds == durationSeconds &&
      other.variants == variants;

    @override
    int get hashCode =>
        mediaId.hashCode +
        mediaType.hashCode +
        (width == null ? 0 : width.hashCode) +
        (height == null ? 0 : height.hashCode) +
        (durationSeconds == null ? 0 : durationSeconds.hashCode) +
        variants.hashCode;

  factory MediaVariantResponse.fromJson(Map<String, dynamic> json) => _$MediaVariantResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MediaVariantResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MediaVariantResponseMediaTypeEnum {
@JsonValue(r'image')
image(r'image'),
@JsonValue(r'video')
video(r'video');

const MediaVariantResponseMediaTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


