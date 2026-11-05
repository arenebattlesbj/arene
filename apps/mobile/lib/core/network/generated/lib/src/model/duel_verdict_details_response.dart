//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/duel_candidate_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'duel_verdict_details_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DuelVerdictDetailsResponse {
  /// Returns a new [DuelVerdictDetailsResponse] instance.
  DuelVerdictDetailsResponse({

    required  this.id,

    required  this.question,

    required  this.category,

    required  this.votingClosesAt,

    required  this.verdictAt,

    required  this.candidates,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final String category;



  @JsonKey(
    
    name: r'votingClosesAt',
    required: true,
    includeIfNull: false,
  )


  final String votingClosesAt;



  @JsonKey(
    
    name: r'verdictAt',
    required: true,
    includeIfNull: false,
  )


  final String verdictAt;



  @JsonKey(
    
    name: r'candidates',
    required: true,
    includeIfNull: false,
  )


  final List<DuelCandidateResponse> candidates;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DuelVerdictDetailsResponse &&
      other.id == id &&
      other.question == question &&
      other.category == category &&
      other.votingClosesAt == votingClosesAt &&
      other.verdictAt == verdictAt &&
      other.candidates == candidates;

    @override
    int get hashCode =>
        id.hashCode +
        question.hashCode +
        category.hashCode +
        votingClosesAt.hashCode +
        verdictAt.hashCode +
        candidates.hashCode;

  factory DuelVerdictDetailsResponse.fromJson(Map<String, dynamic> json) => _$DuelVerdictDetailsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DuelVerdictDetailsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

