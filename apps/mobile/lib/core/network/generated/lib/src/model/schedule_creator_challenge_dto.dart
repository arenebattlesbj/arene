//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'schedule_creator_challenge_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ScheduleCreatorChallengeDto {
  /// Returns a new [ScheduleCreatorChallengeDto] instance.
  ScheduleCreatorChallengeDto({

    required  this.opensAt,

    required  this.votingClosesAt,
  });

  @JsonKey(
    
    name: r'opensAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime opensAt;



  @JsonKey(
    
    name: r'votingClosesAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime votingClosesAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ScheduleCreatorChallengeDto &&
      other.opensAt == opensAt &&
      other.votingClosesAt == votingClosesAt;

    @override
    int get hashCode =>
        opensAt.hashCode +
        votingClosesAt.hashCode;

  factory ScheduleCreatorChallengeDto.fromJson(Map<String, dynamic> json) => _$ScheduleCreatorChallengeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleCreatorChallengeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

