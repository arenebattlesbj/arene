//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/public_live_camp_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_live_battle_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicLiveBattleResponse {
  /// Returns a new [PublicLiveBattleResponse] instance.
  PublicLiveBattleResponse({

    required  this.id,

    required  this.status,

    required  this.startedAt,

    required  this.campA,

    required  this.campB,

    required  this.specialEvent,

    required  this.viewers,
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


  final PublicLiveBattleResponseStatusEnum status;



  @JsonKey(
    
    name: r'startedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? startedAt;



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





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicLiveBattleResponse &&
      other.id == id &&
      other.status == status &&
      other.startedAt == startedAt &&
      other.campA == campA &&
      other.campB == campB &&
      other.specialEvent == specialEvent &&
      other.viewers == viewers;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode +
        (startedAt == null ? 0 : startedAt.hashCode) +
        campA.hashCode +
        campB.hashCode +
        specialEvent.hashCode +
        viewers.hashCode;

  factory PublicLiveBattleResponse.fromJson(Map<String, dynamic> json) => _$PublicLiveBattleResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PublicLiveBattleResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PublicLiveBattleResponseStatusEnum {
@JsonValue(r'LIVE')
LIVE(r'LIVE');

const PublicLiveBattleResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


