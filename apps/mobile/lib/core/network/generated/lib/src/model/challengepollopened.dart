//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'challengepollopened.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CHALLENGEPOLLOPENED {
  /// Returns a new [CHALLENGEPOLLOPENED] instance.
  CHALLENGEPOLLOPENED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.pollId,

    required  this.options,

    required  this.closesAt,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final CHALLENGEPOLLOPENEDTypeEnum type;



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
    
    name: r'options',
    required: true,
    includeIfNull: false,
  )


  final List<String> options;



  @JsonKey(
    
    name: r'closesAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime closesAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CHALLENGEPOLLOPENED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.pollId == pollId &&
      other.options == options &&
      other.closesAt == closesAt;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        pollId.hashCode +
        options.hashCode +
        closesAt.hashCode;

  factory CHALLENGEPOLLOPENED.fromJson(Map<String, dynamic> json) => _$CHALLENGEPOLLOPENEDFromJson(json);

  Map<String, dynamic> toJson() => _$CHALLENGEPOLLOPENEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CHALLENGEPOLLOPENEDTypeEnum {
@JsonValue(r'CHALLENGE_POLL_OPENED')
CHALLENGE_POLL_OPENED(r'CHALLENGE_POLL_OPENED');

const CHALLENGEPOLLOPENEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


