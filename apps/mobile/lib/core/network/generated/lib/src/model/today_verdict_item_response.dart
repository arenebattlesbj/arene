//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/sealed_payload_response.dart';
import 'package:arene_api_client/src/model/duel_verdict_details_response.dart';
import 'package:arene_api_client/src/model/earned_verdict_badge_response.dart';
import 'package:arene_api_client/src/model/revealed_verdict_response_result.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'today_verdict_item_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TodayVerdictItemResponse {
  /// Returns a new [TodayVerdictItemResponse] instance.
  TodayVerdictItemResponse({

    required  this.id,

    required  this.sourceType,

    required  this.sourceId,

    required  this.status,

    required  this.revealAt,

    required  this.duel,

     this.sealed_,

     this.revealedAt,

     this.key,

     this.result,

    required  this.myVoteCandidateId,

    required  this.isDecisiveVoter,

     this.predictionCorrect,

     this.flairEarned,

     this.badgesEarned,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: true,
  )


  final String? id;



  @JsonKey(
    
    name: r'sourceType',
    required: true,
    includeIfNull: false,
  )


  final TodayVerdictItemResponseSourceTypeEnum sourceType;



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


  final TodayVerdictItemResponseStatusEnum status;



  @JsonKey(
    
    name: r'revealAt',
    required: true,
    includeIfNull: false,
  )


  final String revealAt;



  @JsonKey(
    
    name: r'duel',
    required: true,
    includeIfNull: false,
  )


  final DuelVerdictDetailsResponse duel;



  @JsonKey(
    
    name: r'sealed',
    required: false,
    includeIfNull: false,
  )


  final SealedPayloadResponse? sealed_;



  @JsonKey(
    
    name: r'revealedAt',
    required: false,
    includeIfNull: false,
  )


  final String? revealedAt;



  @JsonKey(
    
    name: r'key',
    required: false,
    includeIfNull: false,
  )


  final String? key;



  @JsonKey(
    
    name: r'result',
    required: false,
    includeIfNull: false,
  )


  final RevealedVerdictResponseResult? result;



  @JsonKey(
    
    name: r'myVoteCandidateId',
    required: true,
    includeIfNull: true,
  )


  final String? myVoteCandidateId;



  @JsonKey(
    
    name: r'isDecisiveVoter',
    required: true,
    includeIfNull: false,
  )


  final bool isDecisiveVoter;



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
    bool operator ==(Object other) => identical(this, other) || other is TodayVerdictItemResponse &&
      other.id == id &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.status == status &&
      other.revealAt == revealAt &&
      other.duel == duel &&
      other.sealed_ == sealed_ &&
      other.revealedAt == revealedAt &&
      other.key == key &&
      other.result == result &&
      other.myVoteCandidateId == myVoteCandidateId &&
      other.isDecisiveVoter == isDecisiveVoter &&
      other.predictionCorrect == predictionCorrect &&
      other.flairEarned == flairEarned &&
      other.badgesEarned == badgesEarned;

    @override
    int get hashCode =>
        (id == null ? 0 : id.hashCode) +
        sourceType.hashCode +
        sourceId.hashCode +
        status.hashCode +
        revealAt.hashCode +
        duel.hashCode +
        sealed_.hashCode +
        revealedAt.hashCode +
        key.hashCode +
        result.hashCode +
        (myVoteCandidateId == null ? 0 : myVoteCandidateId.hashCode) +
        isDecisiveVoter.hashCode +
        (predictionCorrect == null ? 0 : predictionCorrect.hashCode) +
        flairEarned.hashCode +
        badgesEarned.hashCode;

  factory TodayVerdictItemResponse.fromJson(Map<String, dynamic> json) => _$TodayVerdictItemResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TodayVerdictItemResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum TodayVerdictItemResponseSourceTypeEnum {
@JsonValue(r'duel')
duel(r'duel');

const TodayVerdictItemResponseSourceTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum TodayVerdictItemResponseStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'sealed')
sealed_(r'sealed'),
@JsonValue(r'revealed')
revealed(r'revealed');

const TodayVerdictItemResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


