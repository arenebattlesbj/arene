//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'upload_url_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UploadUrlResponse {
  /// Returns a new [UploadUrlResponse] instance.
  UploadUrlResponse({

    required  this.mediaId,

    required  this.status,

    required  this.uploadUrl,

    required  this.headers,

    required  this.expiresInSeconds,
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


  final UploadUrlResponseStatusEnum status;



  @JsonKey(
    
    name: r'uploadUrl',
    required: true,
    includeIfNull: false,
  )


  final String uploadUrl;



  @JsonKey(
    
    name: r'headers',
    required: true,
    includeIfNull: false,
  )


  final Map<String, String> headers;



  @JsonKey(
    
    name: r'expiresInSeconds',
    required: true,
    includeIfNull: false,
  )


  final num expiresInSeconds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UploadUrlResponse &&
      other.mediaId == mediaId &&
      other.status == status &&
      other.uploadUrl == uploadUrl &&
      other.headers == headers &&
      other.expiresInSeconds == expiresInSeconds;

    @override
    int get hashCode =>
        mediaId.hashCode +
        status.hashCode +
        uploadUrl.hashCode +
        headers.hashCode +
        expiresInSeconds.hashCode;

  factory UploadUrlResponse.fromJson(Map<String, dynamic> json) => _$UploadUrlResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UploadUrlResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum UploadUrlResponseStatusEnum {
@JsonValue(r'uploading')
uploading(r'uploading');

const UploadUrlResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


