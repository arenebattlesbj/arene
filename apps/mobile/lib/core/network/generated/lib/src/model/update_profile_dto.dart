//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_profile_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateProfileDto {
  /// Returns a new [UpdateProfileDto] instance.
  UpdateProfileDto({

     this.category,

     this.presentation,
  });

  @JsonKey(
    
    name: r'category',
    required: false,
    includeIfNull: false,
  )


  final Object? category;



  @JsonKey(
    
    name: r'presentation',
    required: false,
    includeIfNull: false,
  )


  final Object? presentation;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateProfileDto &&
      other.category == category &&
      other.presentation == presentation;

    @override
    int get hashCode =>
        (category == null ? 0 : category.hashCode) +
        (presentation == null ? 0 : presentation.hashCode);

  factory UpdateProfileDto.fromJson(Map<String, dynamic> json) => _$UpdateProfileDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProfileDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

