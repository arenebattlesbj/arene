//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'moderate_media_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModerateMediaDto {
  /// Returns a new [ModerateMediaDto] instance.
  ModerateMediaDto({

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
    bool operator ==(Object other) => identical(this, other) || other is ModerateMediaDto &&
      other.approved == approved &&
      other.reason == reason;

    @override
    int get hashCode =>
        approved.hashCode +
        reason.hashCode;

  factory ModerateMediaDto.fromJson(Map<String, dynamic> json) => _$ModerateMediaDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ModerateMediaDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

