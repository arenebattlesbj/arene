//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'jury_score_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class JuryScoreDto {
  /// Returns a new [JuryScoreDto] instance.
  JuryScoreDto({

    required  this.jurorId,

    required  this.scoreA,

    required  this.scoreB,
  });

  @JsonKey(
    
    name: r'jurorId',
    required: true,
    includeIfNull: false,
  )


  final String jurorId;



          // minimum: 0
          // maximum: 10
  @JsonKey(
    
    name: r'scoreA',
    required: true,
    includeIfNull: false,
  )


  final num scoreA;



          // minimum: 0
          // maximum: 10
  @JsonKey(
    
    name: r'scoreB',
    required: true,
    includeIfNull: false,
  )


  final num scoreB;





    @override
    bool operator ==(Object other) => identical(this, other) || other is JuryScoreDto &&
      other.jurorId == jurorId &&
      other.scoreA == scoreA &&
      other.scoreB == scoreB;

    @override
    int get hashCode =>
        jurorId.hashCode +
        scoreA.hashCode +
        scoreB.hashCode;

  factory JuryScoreDto.fromJson(Map<String, dynamic> json) => _$JuryScoreDtoFromJson(json);

  Map<String, dynamic> toJson() => _$JuryScoreDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

