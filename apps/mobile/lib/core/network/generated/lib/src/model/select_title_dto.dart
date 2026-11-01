//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'select_title_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SelectTitleDto {
  /// Returns a new [SelectTitleDto] instance.
  SelectTitleDto({

    required  this.titleCode,
  });

  @JsonKey(
    
    name: r'titleCode',
    required: true,
    includeIfNull: false,
  )


  final String titleCode;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SelectTitleDto &&
      other.titleCode == titleCode;

    @override
    int get hashCode =>
        titleCode.hashCode;

  factory SelectTitleDto.fromJson(Map<String, dynamic> json) => _$SelectTitleDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SelectTitleDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

