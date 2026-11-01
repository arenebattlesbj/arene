//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_media_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateMediaDto {
  /// Returns a new [CreateMediaDto] instance.
  CreateMediaDto({

    required  this.mediaType,

    required  this.contentType,

    required  this.sizeBytes,
  });

      /// Images : 4096 px maximum par côté.
  @JsonKey(
    
    name: r'mediaType',
    required: true,
    includeIfNull: false,
  )


  final CreateMediaDtoMediaTypeEnum mediaType;



  @JsonKey(
    
    name: r'contentType',
    required: true,
    includeIfNull: false,
  )


  final CreateMediaDtoContentTypeEnum contentType;



      /// Images : 10 Mo maximum ; vidéos : 100 Mo maximum.
          // minimum: 1
          // maximum: 104857600
  @JsonKey(
    
    name: r'sizeBytes',
    required: true,
    includeIfNull: false,
  )


  final num sizeBytes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateMediaDto &&
      other.mediaType == mediaType &&
      other.contentType == contentType &&
      other.sizeBytes == sizeBytes;

    @override
    int get hashCode =>
        mediaType.hashCode +
        contentType.hashCode +
        sizeBytes.hashCode;

  factory CreateMediaDto.fromJson(Map<String, dynamic> json) => _$CreateMediaDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateMediaDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Images : 4096 px maximum par côté.
enum CreateMediaDtoMediaTypeEnum {
@JsonValue(r'image')
image(r'image'),
@JsonValue(r'video')
video(r'video');

const CreateMediaDtoMediaTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum CreateMediaDtoContentTypeEnum {
@JsonValue(r'image/jpeg')
imageSlashJpeg(r'image/jpeg'),
@JsonValue(r'image/png')
imageSlashPng(r'image/png'),
@JsonValue(r'image/webp')
imageSlashWebp(r'image/webp'),
@JsonValue(r'video/mp4')
videoSlashMp4(r'video/mp4'),
@JsonValue(r'video/quicktime')
videoSlashQuicktime(r'video/quicktime');

const CreateMediaDtoContentTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


