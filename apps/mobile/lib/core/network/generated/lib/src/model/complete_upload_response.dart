//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'complete_upload_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CompleteUploadResponse {
  /// Returns a new [CompleteUploadResponse] instance.
  CompleteUploadResponse({

    required  this.mediaId,

    required  this.status,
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


  final CompleteUploadResponseStatusEnum status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CompleteUploadResponse &&
      other.mediaId == mediaId &&
      other.status == status;

    @override
    int get hashCode =>
        mediaId.hashCode +
        status.hashCode;

  factory CompleteUploadResponse.fromJson(Map<String, dynamic> json) => _$CompleteUploadResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CompleteUploadResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CompleteUploadResponseStatusEnum {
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

const CompleteUploadResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


