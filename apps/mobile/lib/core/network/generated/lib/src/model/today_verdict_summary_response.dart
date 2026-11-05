//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'today_verdict_summary_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TodayVerdictSummaryResponse {
  /// Returns a new [TodayVerdictSummaryResponse] instance.
  TodayVerdictSummaryResponse({

    required  this.correctPredictions,

    required  this.totalPredictions,

    required  this.flairEarned,

    required  this.text,
  });

  @JsonKey(
    
    name: r'correctPredictions',
    required: true,
    includeIfNull: false,
  )


  final num correctPredictions;



  @JsonKey(
    
    name: r'totalPredictions',
    required: true,
    includeIfNull: false,
  )


  final num totalPredictions;



  @JsonKey(
    
    name: r'flairEarned',
    required: true,
    includeIfNull: false,
  )


  final num flairEarned;



  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TodayVerdictSummaryResponse &&
      other.correctPredictions == correctPredictions &&
      other.totalPredictions == totalPredictions &&
      other.flairEarned == flairEarned &&
      other.text == text;

    @override
    int get hashCode =>
        correctPredictions.hashCode +
        totalPredictions.hashCode +
        flairEarned.hashCode +
        text.hashCode;

  factory TodayVerdictSummaryResponse.fromJson(Map<String, dynamic> json) => _$TodayVerdictSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TodayVerdictSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

