//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'moderate_content_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModerateContentDto {
  /// Returns a new [ModerateContentDto] instance.
  ModerateContentDto({

    required  this.approved,

     this.reason,
  });

  @JsonKey(
    
    name: r'approved',
    required: true,
    includeIfNull: false,
  )


  final bool approved;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ModerateContentDto &&
      other.approved == approved &&
      other.reason == reason;

    @override
    int get hashCode =>
        approved.hashCode +
        reason.hashCode;

  factory ModerateContentDto.fromJson(Map<String, dynamic> json) => _$ModerateContentDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ModerateContentDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

