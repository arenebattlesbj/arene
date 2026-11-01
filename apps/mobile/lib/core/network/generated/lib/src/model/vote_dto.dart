//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'vote_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VoteDto {
  /// Returns a new [VoteDto] instance.
  VoteDto({

    required  this.candidateId,
  });

  @JsonKey(
    
    name: r'candidateId',
    required: true,
    includeIfNull: false,
  )


  final String candidateId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VoteDto &&
      other.candidateId == candidateId;

    @override
    int get hashCode =>
        candidateId.hashCode;

  factory VoteDto.fromJson(Map<String, dynamic> json) => _$VoteDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VoteDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

