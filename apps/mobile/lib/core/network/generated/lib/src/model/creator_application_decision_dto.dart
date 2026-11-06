//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'creator_application_decision_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatorApplicationDecisionDto {
  /// Returns a new [CreatorApplicationDecisionDto] instance.
  CreatorApplicationDecisionDto({

    required  this.decision,

     this.reason,
  });

  @JsonKey(
    
    name: r'decision',
    required: true,
    includeIfNull: false,
  )


  final CreatorApplicationDecisionDtoDecisionEnum decision;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatorApplicationDecisionDto &&
      other.decision == decision &&
      other.reason == reason;

    @override
    int get hashCode =>
        decision.hashCode +
        reason.hashCode;

  factory CreatorApplicationDecisionDto.fromJson(Map<String, dynamic> json) => _$CreatorApplicationDecisionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreatorApplicationDecisionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreatorApplicationDecisionDtoDecisionEnum {
@JsonValue(r'accept')
accept(r'accept'),
@JsonValue(r'reject')
reject(r'reject');

const CreatorApplicationDecisionDtoDecisionEnum(this.value);

final String value;

@override
String toString() => value;
}


