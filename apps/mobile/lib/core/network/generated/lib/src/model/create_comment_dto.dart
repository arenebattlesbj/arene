//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_comment_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCommentDto {
  /// Returns a new [CreateCommentDto] instance.
  CreateCommentDto({

    required  this.body,

     this.parentId,
  });

  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'parentId',
    required: false,
    includeIfNull: false,
  )


  final Object? parentId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateCommentDto &&
      other.body == body &&
      other.parentId == parentId;

    @override
    int get hashCode =>
        body.hashCode +
        (parentId == null ? 0 : parentId.hashCode);

  factory CreateCommentDto.fromJson(Map<String, dynamic> json) => _$CreateCommentDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCommentDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

