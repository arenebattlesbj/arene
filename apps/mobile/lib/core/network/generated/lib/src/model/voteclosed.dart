//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'voteclosed.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VOTECLOSED {
  /// Returns a new [VOTECLOSED] instance.
  VOTECLOSED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.round,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final VOTECLOSEDTypeEnum type;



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
    
    name: r'round',
    required: true,
    includeIfNull: false,
  )


  final int round;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VOTECLOSED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.round == round;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        round.hashCode;

  factory VOTECLOSED.fromJson(Map<String, dynamic> json) => _$VOTECLOSEDFromJson(json);

  Map<String, dynamic> toJson() => _$VOTECLOSEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum VOTECLOSEDTypeEnum {
@JsonValue(r'VOTE_CLOSED')
VOTE_CLOSED(r'VOTE_CLOSED');

const VOTECLOSEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


