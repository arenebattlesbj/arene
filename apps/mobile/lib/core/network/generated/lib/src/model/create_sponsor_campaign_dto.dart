//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_sponsor_campaign_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateSponsorCampaignDto {
  /// Returns a new [CreateSponsorCampaignDto] instance.
  CreateSponsorCampaignDto({

    required  this.brandName,

    required  this.duelId,

    required  this.startsAt,

    required  this.endsAt,
  });

  @JsonKey(
    
    name: r'brandName',
    required: true,
    includeIfNull: false,
  )


  final String brandName;



  @JsonKey(
    
    name: r'duelId',
    required: true,
    includeIfNull: false,
  )


  final String duelId;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateSponsorCampaignDto &&
      other.brandName == brandName &&
      other.duelId == duelId &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt;

    @override
    int get hashCode =>
        brandName.hashCode +
        duelId.hashCode +
        startsAt.hashCode +
        endsAt.hashCode;

  factory CreateSponsorCampaignDto.fromJson(Map<String, dynamic> json) => _$CreateSponsorCampaignDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateSponsorCampaignDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

