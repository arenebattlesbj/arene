//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_post_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatePostDto {
  /// Returns a new [CreatePostDto] instance.
  CreatePostDto({

     this.body,

    required  this.mediaIds,

    required  this.visibility,
  });

  @JsonKey(
    
    name: r'body',
    required: false,
    includeIfNull: false,
  )


  final Object? body;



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


  final CreatePostDtoVisibilityEnum visibility;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatePostDto &&
      other.body == body &&
      other.mediaIds == mediaIds &&
      other.visibility == visibility;

    @override
    int get hashCode =>
        (body == null ? 0 : body.hashCode) +
        mediaIds.hashCode +
        visibility.hashCode;

  factory CreatePostDto.fromJson(Map<String, dynamic> json) => _$CreatePostDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreatePostDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreatePostDtoVisibilityEnum {
@JsonValue(r'public')
public(r'public'),
@JsonValue(r'followers')
followers(r'followers');

const CreatePostDtoVisibilityEnum(this.value);

final String value;

@override
String toString() => value;
}


