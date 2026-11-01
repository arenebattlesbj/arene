//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'creator_decision_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatorDecisionDto {
  /// Returns a new [CreatorDecisionDto] instance.
  CreatorDecisionDto({

    required  this.decision,

     this.refusalReason,
  });

  @JsonKey(
    
    name: r'decision',
    required: true,
    includeIfNull: false,
  )


  final CreatorDecisionDtoDecisionEnum decision;



  @JsonKey(
    
    name: r'refusalReason',
    required: false,
    includeIfNull: false,
  )


  final String? refusalReason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatorDecisionDto &&
      other.decision == decision &&
      other.refusalReason == refusalReason;

    @override
    int get hashCode =>
        decision.hashCode +
        refusalReason.hashCode;

  factory CreatorDecisionDto.fromJson(Map<String, dynamic> json) => _$CreatorDecisionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreatorDecisionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreatorDecisionDtoDecisionEnum {
@JsonValue(r'verified')
verified(r'verified'),
@JsonValue(r'refused')
refused(r'refused');

const CreatorDecisionDtoDecisionEnum(this.value);

final String value;

@override
String toString() => value;
}


