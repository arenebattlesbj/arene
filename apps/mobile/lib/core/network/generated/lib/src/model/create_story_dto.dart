//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_story_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateStoryDto {
  /// Returns a new [CreateStoryDto] instance.
  CreateStoryDto({

    required  this.mediaIds,

    required  this.visibility,
  });

  @JsonKey(
    
    name: r'mediaIds',
    required: true,
    includeIfNull: false,
  )


  final Set<String> mediaIds;



  @JsonKey(
    
    name: r'visibility',
    required: true,
    includeIfNull: false,
  )


  final CreateStoryDtoVisibilityEnum visibility;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateStoryDto &&
      other.mediaIds == mediaIds &&
      other.visibility == visibility;

    @override
    int get hashCode =>
        mediaIds.hashCode +
        visibility.hashCode;

  factory CreateStoryDto.fromJson(Map<String, dynamic> json) => _$CreateStoryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateStoryDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreateStoryDtoVisibilityEnum {
@JsonValue(r'public')
public(r'public'),
@JsonValue(r'followers')
followers(r'followers');

const CreateStoryDtoVisibilityEnum(this.value);

final String value;

@override
String toString() => value;
}


