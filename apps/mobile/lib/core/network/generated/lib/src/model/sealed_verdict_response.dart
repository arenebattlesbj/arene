//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/sealed_payload_response.dart';
import 'package:arene_api_client/src/model/duel_verdict_details_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sealed_verdict_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SealedVerdictResponse {
  /// Returns a new [SealedVerdictResponse] instance.
  SealedVerdictResponse({

    required  this.id,

    required  this.sourceType,

    required  this.sourceId,

    required  this.status,

    required  this.revealAt,

    required  this.sealed_,

     this.duel,

     this.myVoteCandidateId,

     this.isDecisiveVoter,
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


  final SealedVerdictResponseSourceTypeEnum sourceType;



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


  final SealedVerdictResponseStatusEnum status;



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





    @override
    bool operator ==(Object other) => identical(this, other) || other is SealedVerdictResponse &&
      other.id == id &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.status == status &&
      other.revealAt == revealAt &&
      other.sealed_ == sealed_ &&
      other.duel == duel &&
      other.myVoteCandidateId == myVoteCandidateId &&
      other.isDecisiveVoter == isDecisiveVoter;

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
        isDecisiveVoter.hashCode;

  factory SealedVerdictResponse.fromJson(Map<String, dynamic> json) => _$SealedVerdictResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SealedVerdictResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum SealedVerdictResponseSourceTypeEnum {
@JsonValue(r'duel')
duel(r'duel'),
@JsonValue(r'battle')
battle(r'battle');

const SealedVerdictResponseSourceTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum SealedVerdictResponseStatusEnum {
@JsonValue(r'sealed')
sealed_(r'sealed');

const SealedVerdictResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


