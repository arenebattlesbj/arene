//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battleended.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BATTLEENDED {
  /// Returns a new [BATTLEENDED] instance.
  BATTLEENDED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.winner,

    required  this.pointsA,

    required  this.pointsB,

    required  this.decidedByTiebreak,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final BATTLEENDEDTypeEnum type;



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
    
    name: r'winner',
    required: true,
    includeIfNull: false,
  )


  final BATTLEENDEDWinnerEnum winner;



  @JsonKey(
    
    name: r'pointsA',
    required: true,
    includeIfNull: false,
  )


  final int pointsA;



  @JsonKey(
    
    name: r'pointsB',
    required: true,
    includeIfNull: false,
  )


  final int pointsB;



  @JsonKey(
    
    name: r'decidedByTiebreak',
    required: true,
    includeIfNull: false,
  )


  final bool decidedByTiebreak;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BATTLEENDED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.winner == winner &&
      other.pointsA == pointsA &&
      other.pointsB == pointsB &&
      other.decidedByTiebreak == decidedByTiebreak;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        winner.hashCode +
        pointsA.hashCode +
        pointsB.hashCode +
        decidedByTiebreak.hashCode;

  factory BATTLEENDED.fromJson(Map<String, dynamic> json) => _$BATTLEENDEDFromJson(json);

  Map<String, dynamic> toJson() => _$BATTLEENDEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum BATTLEENDEDTypeEnum {
@JsonValue(r'BATTLE_ENDED')
BATTLE_ENDED(r'BATTLE_ENDED');

const BATTLEENDEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum BATTLEENDEDWinnerEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const BATTLEENDEDWinnerEnum(this.value);

final String value;

@override
String toString() => value;
}


