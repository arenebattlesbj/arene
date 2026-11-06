//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'submit_creator_application_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubmitCreatorApplicationDto {
  /// Returns a new [SubmitCreatorApplicationDto] instance.
  SubmitCreatorApplicationDto({

    required  this.creatorName,

    required  this.category,

    required  this.mediaId,

    required  this.rulesAccepted,
  });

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
    
    name: r'rulesAccepted',
    required: true,
    includeIfNull: false,
  )


  final bool rulesAccepted;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SubmitCreatorApplicationDto &&
      other.creatorName == creatorName &&
      other.category == category &&
      other.mediaId == mediaId &&
      other.rulesAccepted == rulesAccepted;

    @override
    int get hashCode =>
        creatorName.hashCode +
        category.hashCode +
        mediaId.hashCode +
        rulesAccepted.hashCode;

  factory SubmitCreatorApplicationDto.fromJson(Map<String, dynamic> json) => _$SubmitCreatorApplicationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SubmitCreatorApplicationDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

