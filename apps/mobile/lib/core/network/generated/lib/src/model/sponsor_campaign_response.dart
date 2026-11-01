//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sponsor_campaign_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SponsorCampaignResponse {
  /// Returns a new [SponsorCampaignResponse] instance.
  SponsorCampaignResponse({

    required  this.id,

    required  this.brandName,

    required  this.duelId,

    required  this.startsAt,

    required  this.endsAt,

    required  this.status,

    required  this.createdAt,

    required  this.updatedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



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



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final SponsorCampaignResponseStatusEnum status;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'updatedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime updatedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SponsorCampaignResponse &&
      other.id == id &&
      other.brandName == brandName &&
      other.duelId == duelId &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

    @override
    int get hashCode =>
        id.hashCode +
        brandName.hashCode +
        duelId.hashCode +
        startsAt.hashCode +
        endsAt.hashCode +
        status.hashCode +
        createdAt.hashCode +
        updatedAt.hashCode;

  factory SponsorCampaignResponse.fromJson(Map<String, dynamic> json) => _$SponsorCampaignResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SponsorCampaignResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum SponsorCampaignResponseStatusEnum {
@JsonValue(r'planned')
planned(r'planned'),
@JsonValue(r'active')
active(r'active'),
@JsonValue(r'paused')
paused(r'paused'),
@JsonValue(r'ended')
ended(r'ended');

const SponsorCampaignResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


