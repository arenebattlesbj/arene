//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'moderation_decision_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModerationDecisionDto {
  /// Returns a new [ModerationDecisionDto] instance.
  ModerationDecisionDto({

    required  this.decision,

    required  this.reason,
  });

  @JsonKey(
    
    name: r'decision',
    required: true,
    includeIfNull: false,
  )


  final ModerationDecisionDtoDecisionEnum decision;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ModerationDecisionDto &&
      other.decision == decision &&
      other.reason == reason;

    @override
    int get hashCode =>
        decision.hashCode +
        reason.hashCode;

  factory ModerationDecisionDto.fromJson(Map<String, dynamic> json) => _$ModerationDecisionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ModerationDecisionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ModerationDecisionDtoDecisionEnum {
@JsonValue(r'dismiss')
dismiss(r'dismiss'),
@JsonValue(r'hide')
hide_(r'hide'),
@JsonValue(r'restore')
restore(r'restore'),
@JsonValue(r'suspend_7_days')
suspend7Days(r'suspend_7_days');

const ModerationDecisionDtoDecisionEnum(this.value);

final String value;

@override
String toString() => value;
}


