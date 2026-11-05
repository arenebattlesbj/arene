//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/duel_result_response.dart';
import 'package:arene_api_client/src/model/battle_result_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'revealed_verdict_response_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RevealedVerdictResponseResult {
  /// Returns a new [RevealedVerdictResponseResult] instance.
  RevealedVerdictResponseResult({

    required  this.sourceType,

    required  this.sourceId,

    required  this.decidedAt,

    required  this.candidateAId,

    required  this.candidateBId,

    required  this.winnerId,

    required  this.votesA,

    required  this.votesB,

    required  this.voteMargin,

    required  this.winnerSide,

    required  this.pointsA,

    required  this.pointsB,

    required  this.specialEvent,
  });

  @JsonKey(
    
    name: r'sourceType',
    required: true,
    includeIfNull: false,
  )


  final RevealedVerdictResponseResultSourceTypeEnum sourceType;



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
    
    name: r'candidateAId',
    required: true,
    includeIfNull: false,
  )


  final String candidateAId;



  @JsonKey(
    
    name: r'candidateBId',
    required: true,
    includeIfNull: false,
  )


  final String candidateBId;



  @JsonKey(
    
    name: r'winnerId',
    required: true,
    includeIfNull: false,
  )


  final String winnerId;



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
    
    name: r'voteMargin',
    required: true,
    includeIfNull: false,
  )


  final num voteMargin;



  @JsonKey(
    
    name: r'winnerSide',
    required: true,
    includeIfNull: false,
  )


  final RevealedVerdictResponseResultWinnerSideEnum winnerSide;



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
    
    name: r'specialEvent',
    required: true,
    includeIfNull: false,
  )


  final bool specialEvent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RevealedVerdictResponseResult &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.decidedAt == decidedAt &&
      other.candidateAId == candidateAId &&
      other.candidateBId == candidateBId &&
      other.winnerId == winnerId &&
      other.votesA == votesA &&
      other.votesB == votesB &&
      other.voteMargin == voteMargin &&
      other.winnerSide == winnerSide &&
      other.pointsA == pointsA &&
      other.pointsB == pointsB &&
      other.specialEvent == specialEvent;

    @override
    int get hashCode =>
        sourceType.hashCode +
        sourceId.hashCode +
        decidedAt.hashCode +
        candidateAId.hashCode +
        candidateBId.hashCode +
        winnerId.hashCode +
        votesA.hashCode +
        votesB.hashCode +
        voteMargin.hashCode +
        winnerSide.hashCode +
        pointsA.hashCode +
        pointsB.hashCode +
        specialEvent.hashCode;

  factory RevealedVerdictResponseResult.fromJson(Map<String, dynamic> json) => _$RevealedVerdictResponseResultFromJson(json);

  Map<String, dynamic> toJson() => _$RevealedVerdictResponseResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RevealedVerdictResponseResultSourceTypeEnum {
@JsonValue(r'battle')
battle(r'battle');

const RevealedVerdictResponseResultSourceTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum RevealedVerdictResponseResultWinnerSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const RevealedVerdictResponseResultWinnerSideEnum(this.value);

final String value;

@override
String toString() => value;
}


