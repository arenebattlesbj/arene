//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'respond_creator_challenge_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RespondCreatorChallengeDto {
  /// Returns a new [RespondCreatorChallengeDto] instance.
  RespondCreatorChallengeDto({

    required  this.decision,

     this.mediaId,
  });

  @JsonKey(
    
    name: r'decision',
    required: true,
    includeIfNull: false,
  )


  final RespondCreatorChallengeDtoDecisionEnum decision;



  @JsonKey(
    
    name: r'mediaId',
    required: false,
    includeIfNull: false,
  )


  final String? mediaId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RespondCreatorChallengeDto &&
      other.decision == decision &&
      other.mediaId == mediaId;

    @override
    int get hashCode =>
        decision.hashCode +
        mediaId.hashCode;

  factory RespondCreatorChallengeDto.fromJson(Map<String, dynamic> json) => _$RespondCreatorChallengeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RespondCreatorChallengeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RespondCreatorChallengeDtoDecisionEnum {
@JsonValue(r'accept')
accept(r'accept'),
@JsonValue(r'reject')
reject(r'reject');

const RespondCreatorChallengeDtoDecisionEnum(this.value);

final String value;

@override
String toString() => value;
}


