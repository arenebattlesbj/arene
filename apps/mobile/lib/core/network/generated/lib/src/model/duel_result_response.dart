//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'duel_result_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DuelResultResponse {
  /// Returns a new [DuelResultResponse] instance.
  DuelResultResponse({

    required  this.sourceType,

    required  this.sourceId,

    required  this.decidedAt,

    required  this.candidateAId,

    required  this.candidateBId,

    required  this.winnerId,

    required  this.votesA,

    required  this.votesB,

    required  this.voteMargin,
  });

  @JsonKey(
    
    name: r'sourceType',
    required: true,
    includeIfNull: false,
  )


  final DuelResultResponseSourceTypeEnum sourceType;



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
    includeIfNull: true,
  )


  final String? winnerId;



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





    @override
    bool operator ==(Object other) => identical(this, other) || other is DuelResultResponse &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.decidedAt == decidedAt &&
      other.candidateAId == candidateAId &&
      other.candidateBId == candidateBId &&
      other.winnerId == winnerId &&
      other.votesA == votesA &&
      other.votesB == votesB &&
      other.voteMargin == voteMargin;

    @override
    int get hashCode =>
        sourceType.hashCode +
        sourceId.hashCode +
        decidedAt.hashCode +
        candidateAId.hashCode +
        candidateBId.hashCode +
        (winnerId == null ? 0 : winnerId.hashCode) +
        votesA.hashCode +
        votesB.hashCode +
        voteMargin.hashCode;

  factory DuelResultResponse.fromJson(Map<String, dynamic> json) => _$DuelResultResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DuelResultResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum DuelResultResponseSourceTypeEnum {
@JsonValue(r'duel')
duel(r'duel');

const DuelResultResponseSourceTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


