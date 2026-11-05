//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/today_verdict_item_response.dart';
import 'package:arene_api_client/src/model/today_verdict_summary_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'today_verdicts_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TodayVerdictsResponse {
  /// Returns a new [TodayVerdictsResponse] instance.
  TodayVerdictsResponse({

    required  this.items,

    required  this.nextCursor,

    required  this.summary,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<TodayVerdictItemResponse> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;



  @JsonKey(
    
    name: r'summary',
    required: true,
    includeIfNull: false,
  )


  final TodayVerdictSummaryResponse summary;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TodayVerdictsResponse &&
      other.items == items &&
      other.nextCursor == nextCursor &&
      other.summary == summary;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode) +
        summary.hashCode;

  factory TodayVerdictsResponse.fromJson(Map<String, dynamic> json) => _$TodayVerdictsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TodayVerdictsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

