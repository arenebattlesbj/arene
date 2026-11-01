//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'round_result_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoundResultResponse {
  /// Returns a new [RoundResultResponse] instance.
  RoundResultResponse({

    required  this.winner,

    required  this.publicShareA,

    required  this.juryShareA,

    required  this.scoreA,

    required  this.scoreB,
  });

  @JsonKey(
    
    name: r'winner',
    required: true,
    includeIfNull: true,
  )


  final RoundResultResponseWinnerEnum? winner;



          // minimum: 0
          // maximum: 10000
  @JsonKey(
    
    name: r'publicShareA',
    required: true,
    includeIfNull: false,
  )


  final int publicShareA;



          // minimum: 0
          // maximum: 10000
  @JsonKey(
    
    name: r'juryShareA',
    required: true,
    includeIfNull: false,
  )


  final int juryShareA;



          // minimum: 0
          // maximum: 10000
  @JsonKey(
    
    name: r'scoreA',
    required: true,
    includeIfNull: false,
  )


  final int scoreA;



          // minimum: 0
          // maximum: 10000
  @JsonKey(
    
    name: r'scoreB',
    required: true,
    includeIfNull: false,
  )


  final int scoreB;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RoundResultResponse &&
      other.winner == winner &&
      other.publicShareA == publicShareA &&
      other.juryShareA == juryShareA &&
      other.scoreA == scoreA &&
      other.scoreB == scoreB;

    @override
    int get hashCode =>
        (winner == null ? 0 : winner.hashCode) +
        publicShareA.hashCode +
        juryShareA.hashCode +
        scoreA.hashCode +
        scoreB.hashCode;

  factory RoundResultResponse.fromJson(Map<String, dynamic> json) => _$RoundResultResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RoundResultResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RoundResultResponseWinnerEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const RoundResultResponseWinnerEnum(this.value);

final String value;

@override
String toString() => value;
}


