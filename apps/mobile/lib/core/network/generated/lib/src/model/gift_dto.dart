//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gift_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftDto {
  /// Returns a new [GiftDto] instance.
  GiftDto({

    required  this.giftId,

    required  this.side,

    required  this.donorId,

    required  this.donorName,

    required  this.itemCode,

    required  this.giftTier,

    required  this.energyGain,
  });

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


  final GiftDtoSideEnum side;



  @JsonKey(
    
    name: r'donorId',
    required: true,
    includeIfNull: false,
  )


  final String donorId;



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


  final GiftDtoGiftTierEnum giftTier;



          // minimum: 0
  @JsonKey(
    
    name: r'energyGain',
    required: true,
    includeIfNull: false,
  )


  final num energyGain;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftDto &&
      other.giftId == giftId &&
      other.side == side &&
      other.donorId == donorId &&
      other.donorName == donorName &&
      other.itemCode == itemCode &&
      other.giftTier == giftTier &&
      other.energyGain == energyGain;

    @override
    int get hashCode =>
        giftId.hashCode +
        side.hashCode +
        donorId.hashCode +
        donorName.hashCode +
        itemCode.hashCode +
        giftTier.hashCode +
        energyGain.hashCode;

  factory GiftDto.fromJson(Map<String, dynamic> json) => _$GiftDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GiftDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum GiftDtoSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const GiftDtoSideEnum(this.value);

final String value;

@override
String toString() => value;
}


enum GiftDtoGiftTierEnum {
@JsonValue(r'STANDARD')
STANDARD(r'STANDARD'),
@JsonValue(r'RARE')
RARE(r'RARE'),
@JsonValue(r'LEGENDARY')
LEGENDARY(r'LEGENDARY');

const GiftDtoGiftTierEnum(this.value);

final String value;

@override
String toString() => value;
}


