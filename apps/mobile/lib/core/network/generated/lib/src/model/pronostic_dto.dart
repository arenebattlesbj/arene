//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pronostic_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PronosticDto {
  /// Returns a new [PronosticDto] instance.
  PronosticDto({

    required  this.candidateId,
  });

  @JsonKey(
    
    name: r'candidateId',
    required: true,
    includeIfNull: false,
  )


  final String candidateId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PronosticDto &&
      other.candidateId == candidateId;

    @override
    int get hashCode =>
        candidateId.hashCode;

  factory PronosticDto.fromJson(Map<String, dynamic> json) => _$PronosticDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PronosticDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

