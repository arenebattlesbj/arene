//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'supporterscupawarded.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SUPPORTERSCUPAWARDED {
  /// Returns a new [SUPPORTERSCUPAWARDED] instance.
  SUPPORTERSCUPAWARDED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.side,

    required  this.energyA,

    required  this.energyB,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final SUPPORTERSCUPAWARDEDTypeEnum type;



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
    
    name: r'side',
    required: true,
    includeIfNull: false,
  )


  final SUPPORTERSCUPAWARDEDSideEnum side;



  @JsonKey(
    
    name: r'energyA',
    required: true,
    includeIfNull: false,
  )


  final int energyA;



  @JsonKey(
    
    name: r'energyB',
    required: true,
    includeIfNull: false,
  )


  final int energyB;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SUPPORTERSCUPAWARDED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.side == side &&
      other.energyA == energyA &&
      other.energyB == energyB;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        side.hashCode +
        energyA.hashCode +
        energyB.hashCode;

  factory SUPPORTERSCUPAWARDED.fromJson(Map<String, dynamic> json) => _$SUPPORTERSCUPAWARDEDFromJson(json);

  Map<String, dynamic> toJson() => _$SUPPORTERSCUPAWARDEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum SUPPORTERSCUPAWARDEDTypeEnum {
@JsonValue(r'SUPPORTERS_CUP_AWARDED')
SUPPORTERS_CUP_AWARDED(r'SUPPORTERS_CUP_AWARDED');

const SUPPORTERSCUPAWARDEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum SUPPORTERSCUPAWARDEDSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const SUPPORTERSCUPAWARDEDSideEnum(this.value);

final String value;

@override
String toString() => value;
}


