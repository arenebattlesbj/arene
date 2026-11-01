//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'story_reaction_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StoryReactionDto {
  /// Returns a new [StoryReactionDto] instance.
  StoryReactionDto({

    required  this.reaction,
  });

      /// Réaction rapide autorisée : 👏, ❤️, 😂, 🔥.
  @JsonKey(
    
    name: r'reaction',
    required: true,
    includeIfNull: false,
  )


  final String reaction;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StoryReactionDto &&
      other.reaction == reaction;

    @override
    int get hashCode =>
        reaction.hashCode;

  factory StoryReactionDto.fromJson(Map<String, dynamic> json) => _$StoryReactionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoryReactionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

