//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'side_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SideDto {
  /// Returns a new [SideDto] instance.
  SideDto({

    required  this.side,
  });

  @JsonKey(
    
    name: r'side',
    required: true,
    includeIfNull: false,
  )


  final SideDtoSideEnum side;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SideDto &&
      other.side == side;

    @override
    int get hashCode =>
        side.hashCode;

  factory SideDto.fromJson(Map<String, dynamic> json) => _$SideDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SideDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum SideDtoSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const SideDtoSideEnum(this.value);

final String value;

@override
String toString() => value;
}


