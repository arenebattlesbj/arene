//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'moment_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MomentDto {
  /// Returns a new [MomentDto] instance.
  MomentDto({

    required  this.moment,
  });

  @JsonKey(
    
    name: r'moment',
    required: true,
    includeIfNull: false,
  )


  final MomentDtoMomentEnum moment;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MomentDto &&
      other.moment == moment;

    @override
    int get hashCode =>
        moment.hashCode;

  factory MomentDto.fromJson(Map<String, dynamic> json) => _$MomentDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MomentDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MomentDtoMomentEnum {
@JsonValue(r'CREATORS_ENTRANCE')
CREATORS_ENTRANCE(r'CREATORS_ENTRANCE'),
@JsonValue(r'FINAL_COUNTDOWN')
FINAL_COUNTDOWN(r'FINAL_COUNTDOWN');

const MomentDtoMomentEnum(this.value);

final String value;

@override
String toString() => value;
}


