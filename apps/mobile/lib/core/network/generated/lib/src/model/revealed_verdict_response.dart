//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/duel_verdict_details_response.dart';
import 'package:arene_api_client/src/model/earned_verdict_badge_response.dart';
import 'package:arene_api_client/src/model/revealed_verdict_response_result.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'revealed_verdict_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RevealedVerdictResponse {
  /// Returns a new [RevealedVerdictResponse] instance.
  RevealedVerdictResponse({

    required  this.id,

    required  this.sourceType,

    required  this.sourceId,

    required  this.status,

    required  this.revealAt,

    required  this.revealedAt,

    required  this.key,

    required  this.result,

     this.duel,

     this.myVoteCandidateId,

     this.isDecisiveVoter,

     this.predictionCorrect,

     this.flairEarned,

     this.badgesEarned,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'sourceType',
    required: true,
    includeIfNull: false,
  )


  final RevealedVerdictResponseSourceTypeEnum sourceType;



  @JsonKey(
    
    name: r'sourceId',
    required: true,
    includeIfNull: false,
  )


  final String sourceId;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final RevealedVerdictResponseStatusEnum status;



  @JsonKey(
    
    name: r'revealAt',
    required: true,
    includeIfNull: false,
  )


  final String revealAt;



  @JsonKey(
    
    name: r'revealedAt',
    required: true,
    includeIfNull: false,
  )


  final String revealedAt;



  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'result',
    required: true,
    includeIfNull: false,
  )


  final RevealedVerdictResponseResult result;



  @JsonKey(
    
    name: r'duel',
    required: false,
    includeIfNull: false,
  )


  final DuelVerdictDetailsResponse? duel;



  @JsonKey(
    
    name: r'myVoteCandidateId',
    required: false,
    includeIfNull: false,
  )


  final String? myVoteCandidateId;



  @JsonKey(
    
    name: r'isDecisiveVoter',
    required: false,
    includeIfNull: false,
  )


  final bool? isDecisiveVoter;



  @JsonKey(
    
    name: r'predictionCorrect',
    required: false,
    includeIfNull: false,
  )


  final bool? predictionCorrect;



  @JsonKey(
    
    name: r'flairEarned',
    required: false,
    includeIfNull: false,
  )


  final num? flairEarned;



  @JsonKey(
    
    name: r'badgesEarned',
    required: false,
    includeIfNull: false,
  )


  final List<EarnedVerdictBadgeResponse>? badgesEarned;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RevealedVerdictResponse &&
      other.id == id &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.status == status &&
      other.revealAt == revealAt &&
      other.revealedAt == revealedAt &&
      other.key == key &&
      other.result == result &&
      other.duel == duel &&
      other.myVoteCandidateId == myVoteCandidateId &&
      other.isDecisiveVoter == isDecisiveVoter &&
      other.predictionCorrect == predictionCorrect &&
      other.flairEarned == flairEarned &&
      other.badgesEarned == badgesEarned;

    @override
    int get hashCode =>
        id.hashCode +
        sourceType.hashCode +
        sourceId.hashCode +
        status.hashCode +
        revealAt.hashCode +
        revealedAt.hashCode +
        key.hashCode +
        result.hashCode +
        duel.hashCode +
        (myVoteCandidateId == null ? 0 : myVoteCandidateId.hashCode) +
        isDecisiveVoter.hashCode +
        (predictionCorrect == null ? 0 : predictionCorrect.hashCode) +
        flairEarned.hashCode +
        badgesEarned.hashCode;

  factory RevealedVerdictResponse.fromJson(Map<String, dynamic> json) => _$RevealedVerdictResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RevealedVerdictResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RevealedVerdictResponseSourceTypeEnum {
@JsonValue(r'duel')
duel(r'duel'),
@JsonValue(r'battle')
battle(r'battle');

const RevealedVerdictResponseSourceTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum RevealedVerdictResponseStatusEnum {
@JsonValue(r'revealed')
revealed(r'revealed');

const RevealedVerdictResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


