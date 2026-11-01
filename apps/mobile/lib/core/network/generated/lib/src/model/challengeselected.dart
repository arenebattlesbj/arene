//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'challengeselected.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CHALLENGESELECTED {
  /// Returns a new [CHALLENGESELECTED] instance.
  CHALLENGESELECTED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.pollId,

    required  this.option,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final CHALLENGESELECTEDTypeEnum type;



  @JsonKey(
    
    name: r'battleId',
    required: true,
    includeIfNull: false,
  )


  final String battleId;



          // minimum: 1
  @JsonKey(
    
    name: r'seq',
    required: true,
    includeIfNull: false,
  )


  final int seq;



  @JsonKey(
    
    name: r'at',
    required: true,
    includeIfNull: false,
  )


  final DateTime at;



  @JsonKey(
    
    name: r'pollId',
    required: true,
    includeIfNull: false,
  )


  final String pollId;



  @JsonKey(
    
    name: r'option',
    required: true,
    includeIfNull: false,
  )


  final String option;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CHALLENGESELECTED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.pollId == pollId &&
      other.option == option;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        pollId.hashCode +
        option.hashCode;

  factory CHALLENGESELECTED.fromJson(Map<String, dynamic> json) => _$CHALLENGESELECTEDFromJson(json);

  Map<String, dynamic> toJson() => _$CHALLENGESELECTEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CHALLENGESELECTEDTypeEnum {
@JsonValue(r'CHALLENGE_SELECTED')
CHALLENGE_SELECTED(r'CHALLENGE_SELECTED');

const CHALLENGESELECTEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


