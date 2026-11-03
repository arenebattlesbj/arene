//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battleconfigured.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BATTLECONFIGURED {
  /// Returns a new [BATTLECONFIGURED] instance.
  BATTLECONFIGURED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.specialEvent,

    required  this.publicWeightPercent,

    required  this.juryWeightPercent,

    required  this.creatorAName,

    required  this.creatorACampName,

    required  this.creatorACampColorId,

    required  this.creatorBName,

    required  this.creatorBCampName,

    required  this.creatorBCampColorId,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final BATTLECONFIGUREDTypeEnum type;



  @JsonKey(
    
    name: r'battleId',
    required: true,
    includeIfNull: false,
  )


  final String battleId;



          // minimum: 1
  @JsonKey(
    
    name: r'seq',
    required: true,
    includeIfNull: false,
  )


  final int seq;



  @JsonKey(
    
    name: r'at',
    required: true,
    includeIfNull: false,
  )


  final DateTime at;



  @JsonKey(
    
    name: r'specialEvent',
    required: true,
    includeIfNull: false,
  )


  final bool specialEvent;



  @JsonKey(
    
    name: r'publicWeightPercent',
    required: true,
    includeIfNull: false,
  )


  final int publicWeightPercent;



  @JsonKey(
    
    name: r'juryWeightPercent',
    required: true,
    includeIfNull: false,
  )


  final int juryWeightPercent;



  @JsonKey(
    
    name: r'creatorAName',
    required: true,
    includeIfNull: false,
  )


  final String creatorAName;



  @JsonKey(
    
    name: r'creatorACampName',
    required: true,
    includeIfNull: false,
  )


  final String creatorACampName;



  @JsonKey(
    
    name: r'creatorACampColorId',
    required: true,
    includeIfNull: false,
  )


  final BATTLECONFIGUREDCreatorACampColorIdEnum creatorACampColorId;



  @JsonKey(
    
    name: r'creatorBName',
    required: true,
    includeIfNull: false,
  )


  final String creatorBName;



  @JsonKey(
    
    name: r'creatorBCampName',
    required: true,
    includeIfNull: false,
  )


  final String creatorBCampName;



  @JsonKey(
    
    name: r'creatorBCampColorId',
    required: true,
    includeIfNull: false,
  )


  final BATTLECONFIGUREDCreatorBCampColorIdEnum creatorBCampColorId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BATTLECONFIGURED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.specialEvent == specialEvent &&
      other.publicWeightPercent == publicWeightPercent &&
      other.juryWeightPercent == juryWeightPercent &&
      other.creatorAName == creatorAName &&
      other.creatorACampName == creatorACampName &&
      other.creatorACampColorId == creatorACampColorId &&
      other.creatorBName == creatorBName &&
      other.creatorBCampName == creatorBCampName &&
      other.creatorBCampColorId == creatorBCampColorId;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        specialEvent.hashCode +
        publicWeightPercent.hashCode +
        juryWeightPercent.hashCode +
        creatorAName.hashCode +
        creatorACampName.hashCode +
        creatorACampColorId.hashCode +
        creatorBName.hashCode +
        creatorBCampName.hashCode +
        creatorBCampColorId.hashCode;

  factory BATTLECONFIGURED.fromJson(Map<String, dynamic> json) => _$BATTLECONFIGUREDFromJson(json);

  Map<String, dynamic> toJson() => _$BATTLECONFIGUREDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum BATTLECONFIGUREDTypeEnum {
@JsonValue(r'BATTLE_CONFIGURED')
BATTLE_CONFIGURED(r'BATTLE_CONFIGURED');

const BATTLECONFIGUREDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum BATTLECONFIGUREDCreatorACampColorIdEnum {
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

const BATTLECONFIGUREDCreatorACampColorIdEnum(this.value);

final String value;

@override
String toString() => value;
}


enum BATTLECONFIGUREDCreatorBCampColorIdEnum {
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

const BATTLECONFIGUREDCreatorBCampColorIdEnum(this.value);

final String value;

@override
String toString() => value;
}


