//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'creator_application_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatorApplicationResponse {
  /// Returns a new [CreatorApplicationResponse] instance.
  CreatorApplicationResponse({

    required  this.id,

    required  this.creatorName,

    required  this.category,

    required  this.mediaId,

    required  this.status,

    required  this.reason,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'creatorName',
    required: true,
    includeIfNull: false,
  )


  final String creatorName;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final String category;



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


  final CreatorApplicationResponseStatusEnum status;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: true,
  )


  final String? reason;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatorApplicationResponse &&
      other.id == id &&
      other.creatorName == creatorName &&
      other.category == category &&
      other.mediaId == mediaId &&
      other.status == status &&
      other.reason == reason &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        creatorName.hashCode +
        category.hashCode +
        mediaId.hashCode +
        status.hashCode +
        (reason == null ? 0 : reason.hashCode) +
        createdAt.hashCode;

  factory CreatorApplicationResponse.fromJson(Map<String, dynamic> json) => _$CreatorApplicationResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreatorApplicationResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreatorApplicationResponseStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'accepted')
accepted(r'accepted'),
@JsonValue(r'rejected')
rejected(r'rejected');

const CreatorApplicationResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


