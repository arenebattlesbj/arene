//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battlestatuschanged.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BATTLESTATUSCHANGED {
  /// Returns a new [BATTLESTATUSCHANGED] instance.
  BATTLESTATUSCHANGED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.status,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final BATTLESTATUSCHANGEDTypeEnum type;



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
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final BATTLESTATUSCHANGEDStatusEnum status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BATTLESTATUSCHANGED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.status == status;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        status.hashCode;

  factory BATTLESTATUSCHANGED.fromJson(Map<String, dynamic> json) => _$BATTLESTATUSCHANGEDFromJson(json);

  Map<String, dynamic> toJson() => _$BATTLESTATUSCHANGEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum BATTLESTATUSCHANGEDTypeEnum {
@JsonValue(r'BATTLE_STATUS_CHANGED')
BATTLE_STATUS_CHANGED(r'BATTLE_STATUS_CHANGED');

const BATTLESTATUSCHANGEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum BATTLESTATUSCHANGEDStatusEnum {
@JsonValue(r'DRAFT')
DRAFT(r'DRAFT'),
@JsonValue(r'SCHEDULED')
SCHEDULED(r'SCHEDULED'),
@JsonValue(r'PREPARATION')
PREPARATION(r'PREPARATION'),
@JsonValue(r'LIVE')
LIVE(r'LIVE'),
@JsonValue(r'ENDED')
ENDED(r'ENDED'),
@JsonValue(r'ARCHIVED')
ARCHIVED(r'ARCHIVED'),
@JsonValue(r'POSTPONED')
POSTPONED(r'POSTPONED'),
@JsonValue(r'CANCELLED')
CANCELLED(r'CANCELLED'),
@JsonValue(r'INTERRUPTED')
INTERRUPTED(r'INTERRUPTED'),
@JsonValue(r'SUSPENDED')
SUSPENDED(r'SUSPENDED');

const BATTLESTATUSCHANGEDStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


