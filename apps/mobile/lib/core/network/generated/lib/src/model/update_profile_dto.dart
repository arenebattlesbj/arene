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

     this.campName,

     this.campColorId,

     this.avatarMediaId,

     this.coverMediaId,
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



  @JsonKey(
    
    name: r'campName',
    required: false,
    includeIfNull: false,
  )


  final Object? campName;



  @JsonKey(
    
    name: r'campColorId',
    required: false,
    includeIfNull: false,
  )


  final UpdateProfileDtoCampColorIdEnum? campColorId;



  @JsonKey(
    
    name: r'avatarMediaId',
    required: false,
    includeIfNull: false,
  )


  final Object? avatarMediaId;



  @JsonKey(
    
    name: r'coverMediaId',
    required: false,
    includeIfNull: false,
  )


  final Object? coverMediaId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateProfileDto &&
      other.category == category &&
      other.presentation == presentation &&
      other.campName == campName &&
      other.campColorId == campColorId &&
      other.avatarMediaId == avatarMediaId &&
      other.coverMediaId == coverMediaId;

    @override
    int get hashCode =>
        (category == null ? 0 : category.hashCode) +
        (presentation == null ? 0 : presentation.hashCode) +
        (campName == null ? 0 : campName.hashCode) +
        (campColorId == null ? 0 : campColorId.hashCode) +
        (avatarMediaId == null ? 0 : avatarMediaId.hashCode) +
        (coverMediaId == null ? 0 : coverMediaId.hashCode);

  factory UpdateProfileDto.fromJson(Map<String, dynamic> json) => _$UpdateProfileDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProfileDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum UpdateProfileDtoCampColorIdEnum {
@JsonValue(r'lagoon')
lagoon(r'lagoon'),
@JsonValue(r'electric_blue')
electricBlue(r'electric_blue'),
@JsonValue(r'jade')
jade(r'jade'),
@JsonValue(r'violet')
violet(r'violet'),
@JsonValue(r'rose')
rose(r'rose'),
@JsonValue(r'coral')
coral(r'coral'),
@JsonValue(r'turquoise')
turquoise(r'turquoise'),
@JsonValue(r'citron')
citron(r'citron');

const UpdateProfileDtoCampColorIdEnum(this.value);

final String value;

@override
String toString() => value;
}


