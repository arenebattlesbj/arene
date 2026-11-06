//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_creator_challenge_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCreatorChallengeDto {
  /// Returns a new [CreateCreatorChallengeDto] instance.
  CreateCreatorChallengeDto({

    required  this.question,

    required  this.mediaId,
  });

  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;



  @JsonKey(
    
    name: r'mediaId',
    required: true,
    includeIfNull: false,
  )


  final String mediaId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateCreatorChallengeDto &&
      other.question == question &&
      other.mediaId == mediaId;

    @override
    int get hashCode =>
        question.hashCode +
        mediaId.hashCode;

  factory CreateCreatorChallengeDto.fromJson(Map<String, dynamic> json) => _$CreateCreatorChallengeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCreatorChallengeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

