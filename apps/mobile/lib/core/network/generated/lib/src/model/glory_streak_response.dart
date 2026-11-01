//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'glory_streak_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GloryStreakResponse {
  /// Returns a new [GloryStreakResponse] instance.
  GloryStreakResponse({

    required  this.lastActivityDay,

    required  this.voteStreakDays,

    required  this.predictionStreak,
  });

  @JsonKey(
    
    name: r'lastActivityDay',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastActivityDay;



          // minimum: 0
  @JsonKey(
    
    name: r'voteStreakDays',
    required: true,
    includeIfNull: false,
  )


  final num voteStreakDays;



          // minimum: 0
  @JsonKey(
    
    name: r'predictionStreak',
    required: true,
    includeIfNull: false,
  )


  final num predictionStreak;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GloryStreakResponse &&
      other.lastActivityDay == lastActivityDay &&
      other.voteStreakDays == voteStreakDays &&
      other.predictionStreak == predictionStreak;

    @override
    int get hashCode =>
        (lastActivityDay == null ? 0 : lastActivityDay.hashCode) +
        voteStreakDays.hashCode +
        predictionStreak.hashCode;

  factory GloryStreakResponse.fromJson(Map<String, dynamic> json) => _$GloryStreakResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GloryStreakResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

