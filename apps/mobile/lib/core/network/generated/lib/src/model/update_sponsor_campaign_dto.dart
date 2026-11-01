//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_sponsor_campaign_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateSponsorCampaignDto {
  /// Returns a new [UpdateSponsorCampaignDto] instance.
  UpdateSponsorCampaignDto({

    required  this.id,

     this.brandName,

     this.startsAt,

     this.endsAt,

     this.status,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'brandName',
    required: false,
    includeIfNull: false,
  )


  final String? brandName;



  @JsonKey(
    
    name: r'startsAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? startsAt;



  @JsonKey(
    
    name: r'endsAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? endsAt;



  @JsonKey(
    
    name: r'status',
    required: false,
    includeIfNull: false,
  )


  final UpdateSponsorCampaignDtoStatusEnum? status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateSponsorCampaignDto &&
      other.id == id &&
      other.brandName == brandName &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.status == status;

    @override
    int get hashCode =>
        id.hashCode +
        brandName.hashCode +
        startsAt.hashCode +
        endsAt.hashCode +
        status.hashCode;

  factory UpdateSponsorCampaignDto.fromJson(Map<String, dynamic> json) => _$UpdateSponsorCampaignDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateSponsorCampaignDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum UpdateSponsorCampaignDtoStatusEnum {
@JsonValue(r'planned')
planned(r'planned'),
@JsonValue(r'active')
active(r'active'),
@JsonValue(r'paused')
paused(r'paused'),
@JsonValue(r'ended')
ended(r'ended');

const UpdateSponsorCampaignDtoStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


