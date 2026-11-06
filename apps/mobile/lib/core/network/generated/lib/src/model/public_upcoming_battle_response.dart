//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/public_live_camp_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_upcoming_battle_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicUpcomingBattleResponse {
  /// Returns a new [PublicUpcomingBattleResponse] instance.
  PublicUpcomingBattleResponse({

    required  this.id,

    required  this.status,

    required  this.scheduledAt,

    required  this.campA,

    required  this.campB,

    required  this.specialEvent,

    required  this.viewers,

    required  this.reminded,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final PublicUpcomingBattleResponseStatusEnum status;



  @JsonKey(
    
    name: r'scheduledAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime scheduledAt;



  @JsonKey(
    
    name: r'campA',
    required: true,
    includeIfNull: false,
  )


  final PublicLiveCampResponse campA;



  @JsonKey(
    
    name: r'campB',
    required: true,
    includeIfNull: false,
  )


  final PublicLiveCampResponse campB;



  @JsonKey(
    
    name: r'specialEvent',
    required: true,
    includeIfNull: false,
  )


  final bool specialEvent;



          // minimum: 0
  @JsonKey(
    
    name: r'viewers',
    required: true,
    includeIfNull: false,
  )


  final num viewers;



  @JsonKey(
    
    name: r'reminded',
    required: true,
    includeIfNull: false,
  )


  final bool reminded;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicUpcomingBattleResponse &&
      other.id == id &&
      other.status == status &&
      other.scheduledAt == scheduledAt &&
      other.campA == campA &&
      other.campB == campB &&
      other.specialEvent == specialEvent &&
      other.viewers == viewers &&
      other.reminded == reminded;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode +
        scheduledAt.hashCode +
        campA.hashCode +
        campB.hashCode +
        specialEvent.hashCode +
        viewers.hashCode +
        reminded.hashCode;

  factory PublicUpcomingBattleResponse.fromJson(Map<String, dynamic> json) => _$PublicUpcomingBattleResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PublicUpcomingBattleResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PublicUpcomingBattleResponseStatusEnum {
@JsonValue(r'SCHEDULED')
SCHEDULED(r'SCHEDULED');

const PublicUpcomingBattleResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


