//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'roundstarted.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ROUNDSTARTED {
  /// Returns a new [ROUNDSTARTED] instance.
  ROUNDSTARTED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.round,

    required  this.weight,

    required  this.kind,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ROUNDSTARTEDTypeEnum type;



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
    
    name: r'round',
    required: true,
    includeIfNull: false,
  )


  final int round;



  @JsonKey(
    
    name: r'weight',
    required: true,
    includeIfNull: false,
  )


  final int weight;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final ROUNDSTARTEDKindEnum kind;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ROUNDSTARTED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.round == round &&
      other.weight == weight &&
      other.kind == kind;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        round.hashCode +
        weight.hashCode +
        kind.hashCode;

  factory ROUNDSTARTED.fromJson(Map<String, dynamic> json) => _$ROUNDSTARTEDFromJson(json);

  Map<String, dynamic> toJson() => _$ROUNDSTARTEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ROUNDSTARTEDTypeEnum {
@JsonValue(r'ROUND_STARTED')
ROUND_STARTED(r'ROUND_STARTED');

const ROUNDSTARTEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum ROUNDSTARTEDKindEnum {
@JsonValue(r'NORMAL')
NORMAL(r'NORMAL'),
@JsonValue(r'TIEBREAK')
TIEBREAK(r'TIEBREAK');

const ROUNDSTARTEDKindEnum(this.value);

final String value;

@override
String toString() => value;
}


