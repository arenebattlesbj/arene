//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/sealed_payload_response.dart';
import 'package:arene_api_client/src/model/duel_verdict_details_response.dart';
import 'package:arene_api_client/src/model/revealed_verdict_response.dart';
import 'package:arene_api_client/src/model/sealed_verdict_response.dart';
import 'package:arene_api_client/src/model/earned_verdict_badge_response.dart';
import 'package:arene_api_client/src/model/revealed_verdict_response_result.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'verdict_controller_get_by_source200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VerdictControllerGetBySource200Response {
  /// Returns a new [VerdictControllerGetBySource200Response] instance.
  VerdictControllerGetBySource200Response({

    required  this.id,

    required  this.sourceType,

    required  this.sourceId,

    required  this.status,

    required  this.revealAt,

    required  this.sealed_,

     this.duel,

     this.myVoteCandidateId,

     this.isDecisiveVoter,

    required  this.revealedAt,

    required  this.key,

    required  this.result,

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


  final VerdictControllerGetBySource200ResponseSourceTypeEnum sourceType;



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


  final VerdictControllerGetBySource200ResponseStatusEnum status;



  @JsonKey(
    
    name: r'revealAt',
    required: true,
    includeIfNull: false,
  )


  final String revealAt;



  @JsonKey(
    
    name: r'sealed',
    required: true,
    includeIfNull: false,
  )


  final SealedPayloadResponse sealed_;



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
    bool operator ==(Object other) => identical(this, other) || other is VerdictControllerGetBySource200Response &&
      other.id == id &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.status == status &&
      other.revealAt == revealAt &&
      other.sealed_ == sealed_ &&
      other.duel == duel &&
      other.myVoteCandidateId == myVoteCandidateId &&
      other.isDecisiveVoter == isDecisiveVoter &&
      other.revealedAt == revealedAt &&
      other.key == key &&
      other.result == result &&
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
        sealed_.hashCode +
        duel.hashCode +
        (myVoteCandidateId == null ? 0 : myVoteCandidateId.hashCode) +
        isDecisiveVoter.hashCode +
        revealedAt.hashCode +
        key.hashCode +
        result.hashCode +
        (predictionCorrect == null ? 0 : predictionCorrect.hashCode) +
        flairEarned.hashCode +
        badgesEarned.hashCode;

  factory VerdictControllerGetBySource200Response.fromJson(Map<String, dynamic> json) => _$VerdictControllerGetBySource200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VerdictControllerGetBySource200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum VerdictControllerGetBySource200ResponseSourceTypeEnum {
@JsonValue(r'duel')
duel(r'duel'),
@JsonValue(r'battle')
battle(r'battle');

const VerdictControllerGetBySource200ResponseSourceTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum VerdictControllerGetBySource200ResponseStatusEnum {
@JsonValue(r'revealed')
revealed(r'revealed');

const VerdictControllerGetBySource200ResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


