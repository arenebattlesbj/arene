//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'giftconfirmed.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GIFTCONFIRMED {
  /// Returns a new [GIFTCONFIRMED] instance.
  GIFTCONFIRMED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.giftId,

    required  this.side,

    required  this.donorName,

    required  this.itemCode,

    required  this.giftTier,

    required  this.energyGain,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final GIFTCONFIRMEDTypeEnum type;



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
    
    name: r'giftId',
    required: true,
    includeIfNull: false,
  )


  final String giftId;



  @JsonKey(
    
    name: r'side',
    required: true,
    includeIfNull: false,
  )


  final GIFTCONFIRMEDSideEnum side;



  @JsonKey(
    
    name: r'donorName',
    required: true,
    includeIfNull: false,
  )


  final String donorName;



  @JsonKey(
    
    name: r'itemCode',
    required: true,
    includeIfNull: false,
  )


  final String itemCode;



  @JsonKey(
    
    name: r'giftTier',
    required: true,
    includeIfNull: false,
  )


  final GIFTCONFIRMEDGiftTierEnum giftTier;



  @JsonKey(
    
    name: r'energyGain',
    required: true,
    includeIfNull: false,
  )


  final int energyGain;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GIFTCONFIRMED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.giftId == giftId &&
      other.side == side &&
      other.donorName == donorName &&
      other.itemCode == itemCode &&
      other.giftTier == giftTier &&
      other.energyGain == energyGain;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        giftId.hashCode +
        side.hashCode +
        donorName.hashCode +
        itemCode.hashCode +
        giftTier.hashCode +
        energyGain.hashCode;

  factory GIFTCONFIRMED.fromJson(Map<String, dynamic> json) => _$GIFTCONFIRMEDFromJson(json);

  Map<String, dynamic> toJson() => _$GIFTCONFIRMEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum GIFTCONFIRMEDTypeEnum {
@JsonValue(r'GIFT_CONFIRMED')
GIFT_CONFIRMED(r'GIFT_CONFIRMED');

const GIFTCONFIRMEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum GIFTCONFIRMEDSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const GIFTCONFIRMEDSideEnum(this.value);

final String value;

@override
String toString() => value;
}


enum GIFTCONFIRMEDGiftTierEnum {
@JsonValue(r'STANDARD')
STANDARD(r'STANDARD'),
@JsonValue(r'RARE')
RARE(r'RARE'),
@JsonValue(r'LEGENDARY')
LEGENDARY(r'LEGENDARY');

const GIFTCONFIRMEDGiftTierEnum(this.value);

final String value;

@override
String toString() => value;
}


