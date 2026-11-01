//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'creator_verification_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatorVerificationDto {
  /// Returns a new [CreatorVerificationDto] instance.
  CreatorVerificationDto({

    required  this.socialLinks,

    required  this.followerCount,

    required  this.presentation,
  });

  @JsonKey(
    
    name: r'socialLinks',
    required: true,
    includeIfNull: false,
  )


  final List<String> socialLinks;



          // minimum: 0
          // maximum: 100000000
  @JsonKey(
    
    name: r'followerCount',
    required: true,
    includeIfNull: false,
  )


  final num followerCount;



  @JsonKey(
    
    name: r'presentation',
    required: true,
    includeIfNull: false,
  )


  final String presentation;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatorVerificationDto &&
      other.socialLinks == socialLinks &&
      other.followerCount == followerCount &&
      other.presentation == presentation;

    @override
    int get hashCode =>
        socialLinks.hashCode +
        followerCount.hashCode +
        presentation.hashCode;

  factory CreatorVerificationDto.fromJson(Map<String, dynamic> json) => _$CreatorVerificationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreatorVerificationDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

