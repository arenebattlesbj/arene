//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'roundrevealed.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ROUNDREVEALED {
  /// Returns a new [ROUNDREVEALED] instance.
  ROUNDREVEALED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.round,

    required  this.winner,

    required  this.publicShareA,

    required  this.juryShareA,

    required  this.juryCounted,

    required  this.scoreA,

    required  this.scoreB,

    required  this.pointsA,

    required  this.pointsB,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ROUNDREVEALEDTypeEnum type;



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
    
    name: r'winner',
    required: true,
    includeIfNull: false,
  )


  final ROUNDREVEALEDWinnerEnum winner;



  @JsonKey(
    
    name: r'publicShareA',
    required: true,
    includeIfNull: false,
  )


  final int publicShareA;



  @JsonKey(
    
    name: r'juryShareA',
    required: true,
    includeIfNull: false,
  )


  final int juryShareA;



  @JsonKey(
    
    name: r'juryCounted',
    required: true,
    includeIfNull: false,
  )


  final bool juryCounted;



  @JsonKey(
    
    name: r'scoreA',
    required: true,
    includeIfNull: false,
  )


  final int scoreA;



  @JsonKey(
    
    name: r'scoreB',
    required: true,
    includeIfNull: false,
  )


  final int scoreB;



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





    @override
    bool operator ==(Object other) => identical(this, other) || other is ROUNDREVEALED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.round == round &&
      other.winner == winner &&
      other.publicShareA == publicShareA &&
      other.juryShareA == juryShareA &&
      other.juryCounted == juryCounted &&
      other.scoreA == scoreA &&
      other.scoreB == scoreB &&
      other.pointsA == pointsA &&
      other.pointsB == pointsB;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        round.hashCode +
        winner.hashCode +
        publicShareA.hashCode +
        juryShareA.hashCode +
        juryCounted.hashCode +
        scoreA.hashCode +
        scoreB.hashCode +
        pointsA.hashCode +
        pointsB.hashCode;

  factory ROUNDREVEALED.fromJson(Map<String, dynamic> json) => _$ROUNDREVEALEDFromJson(json);

  Map<String, dynamic> toJson() => _$ROUNDREVEALEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ROUNDREVEALEDTypeEnum {
@JsonValue(r'ROUND_REVEALED')
ROUND_REVEALED(r'ROUND_REVEALED');

const ROUNDREVEALEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum ROUNDREVEALEDWinnerEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B'),
@JsonValue(r'DRAW')
DRAW(r'DRAW');

const ROUNDREVEALEDWinnerEnum(this.value);

final String value;

@override
String toString() => value;
}


