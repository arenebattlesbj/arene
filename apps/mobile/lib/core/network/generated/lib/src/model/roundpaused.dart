//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'roundpaused.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ROUNDPAUSED {
  /// Returns a new [ROUNDPAUSED] instance.
  ROUNDPAUSED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.round,

    required  this.reason,

    required  this.resumeBy,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ROUNDPAUSEDTypeEnum type;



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



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;



  @JsonKey(
    
    name: r'resumeBy',
    required: true,
    includeIfNull: false,
  )


  final DateTime resumeBy;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ROUNDPAUSED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.round == round &&
      other.reason == reason &&
      other.resumeBy == resumeBy;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        round.hashCode +
        reason.hashCode +
        resumeBy.hashCode;

  factory ROUNDPAUSED.fromJson(Map<String, dynamic> json) => _$ROUNDPAUSEDFromJson(json);

  Map<String, dynamic> toJson() => _$ROUNDPAUSEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ROUNDPAUSEDTypeEnum {
@JsonValue(r'ROUND_PAUSED')
ROUND_PAUSED(r'ROUND_PAUSED');

const ROUNDPAUSEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


