//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'vote_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VoteResponse {
  /// Returns a new [VoteResponse] instance.
  VoteResponse({

    required  this.duelId,

    required  this.selectedCandidateId,

    required  this.receipt,

    required  this.voterCount,

    required  this.trend,
  });

  @JsonKey(
    
    name: r'duelId',
    required: true,
    includeIfNull: false,
  )


  final String duelId;



  @JsonKey(
    
    name: r'selectedCandidateId',
    required: true,
    includeIfNull: false,
  )


  final String selectedCandidateId;



  @JsonKey(
    
    name: r'receipt',
    required: true,
    includeIfNull: false,
  )


  final Map<String, Object> receipt;



          // minimum: 0
  @JsonKey(
    
    name: r'voterCount',
    required: true,
    includeIfNull: false,
  )


  final num voterCount;



  @JsonKey(
    
    name: r'trend',
    required: true,
    includeIfNull: true,
  )


  final Map<String, Object>? trend;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VoteResponse &&
      other.duelId == duelId &&
      other.selectedCandidateId == selectedCandidateId &&
      other.receipt == receipt &&
      other.voterCount == voterCount &&
      other.trend == trend;

    @override
    int get hashCode =>
        duelId.hashCode +
        selectedCandidateId.hashCode +
        receipt.hashCode +
        voterCount.hashCode +
        (trend == null ? 0 : trend.hashCode);

  factory VoteResponse.fromJson(Map<String, dynamic> json) => _$VoteResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VoteResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

