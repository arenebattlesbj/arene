//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_result_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleResultResponse {
  /// Returns a new [BattleResultResponse] instance.
  BattleResultResponse({

    required  this.sourceType,

    required  this.sourceId,

    required  this.decidedAt,

    required  this.winnerId,

    required  this.winnerSide,

    required  this.pointsA,

    required  this.pointsB,

    required  this.votesA,

    required  this.votesB,

    required  this.specialEvent,
  });

  @JsonKey(
    
    name: r'sourceType',
    required: true,
    includeIfNull: false,
  )


  final BattleResultResponseSourceTypeEnum sourceType;



  @JsonKey(
    
    name: r'sourceId',
    required: true,
    includeIfNull: false,
  )


  final String sourceId;



  @JsonKey(
    
    name: r'decidedAt',
    required: true,
    includeIfNull: false,
  )


  final String decidedAt;



  @JsonKey(
    
    name: r'winnerId',
    required: true,
    includeIfNull: false,
  )


  final String winnerId;



  @JsonKey(
    
    name: r'winnerSide',
    required: true,
    includeIfNull: false,
  )


  final BattleResultResponseWinnerSideEnum winnerSide;



  @JsonKey(
    
    name: r'pointsA',
    required: true,
    includeIfNull: false,
  )


  final num pointsA;



  @JsonKey(
    
    name: r'pointsB',
    required: true,
    includeIfNull: false,
  )


  final num pointsB;



  @JsonKey(
    
    name: r'votesA',
    required: true,
    includeIfNull: false,
  )


  final num votesA;



  @JsonKey(
    
    name: r'votesB',
    required: true,
    includeIfNull: false,
  )


  final num votesB;



  @JsonKey(
    
    name: r'specialEvent',
    required: true,
    includeIfNull: false,
  )


  final bool specialEvent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BattleResultResponse &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.decidedAt == decidedAt &&
      other.winnerId == winnerId &&
      other.winnerSide == winnerSide &&
      other.pointsA == pointsA &&
      other.pointsB == pointsB &&
      other.votesA == votesA &&
      other.votesB == votesB &&
      other.specialEvent == specialEvent;

    @override
    int get hashCode =>
        sourceType.hashCode +
        sourceId.hashCode +
        decidedAt.hashCode +
        winnerId.hashCode +
        winnerSide.hashCode +
        pointsA.hashCode +
        pointsB.hashCode +
        votesA.hashCode +
        votesB.hashCode +
        specialEvent.hashCode;

  factory BattleResultResponse.fromJson(Map<String, dynamic> json) => _$BattleResultResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BattleResultResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum BattleResultResponseSourceTypeEnum {
@JsonValue(r'battle')
battle(r'battle');

const BattleResultResponseSourceTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum BattleResultResponseWinnerSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const BattleResultResponseWinnerSideEnum(this.value);

final String value;

@override
String toString() => value;
}


