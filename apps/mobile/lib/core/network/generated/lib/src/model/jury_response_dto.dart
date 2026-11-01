//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'jury_response_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class JuryResponseDto {
  /// Returns a new [JuryResponseDto] instance.
  JuryResponseDto({

    required  this.response,
  });

  @JsonKey(
    
    name: r'response',
    required: true,
    includeIfNull: false,
  )


  final JuryResponseDtoResponseEnum response;





    @override
    bool operator ==(Object other) => identical(this, other) || other is JuryResponseDto &&
      other.response == response;

    @override
    int get hashCode =>
        response.hashCode;

  factory JuryResponseDto.fromJson(Map<String, dynamic> json) => _$JuryResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$JuryResponseDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum JuryResponseDtoResponseEnum {
@JsonValue(r'accept')
accept(r'accept'),
@JsonValue(r'decline')
decline(r'decline');

const JuryResponseDtoResponseEnum(this.value);

final String value;

@override
String toString() => value;
}


