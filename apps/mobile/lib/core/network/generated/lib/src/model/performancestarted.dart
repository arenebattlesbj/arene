//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'performancestarted.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PERFORMANCESTARTED {
  /// Returns a new [PERFORMANCESTARTED] instance.
  PERFORMANCESTARTED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.round,

    required  this.side,

    required  this.endsAt,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final PERFORMANCESTARTEDTypeEnum type;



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
    
    name: r'side',
    required: true,
    includeIfNull: false,
  )


  final PERFORMANCESTARTEDSideEnum side;



  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PERFORMANCESTARTED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.round == round &&
      other.side == side &&
      other.endsAt == endsAt;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        round.hashCode +
        side.hashCode +
        endsAt.hashCode;

  factory PERFORMANCESTARTED.fromJson(Map<String, dynamic> json) => _$PERFORMANCESTARTEDFromJson(json);

  Map<String, dynamic> toJson() => _$PERFORMANCESTARTEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PERFORMANCESTARTEDTypeEnum {
@JsonValue(r'PERFORMANCE_STARTED')
PERFORMANCE_STARTED(r'PERFORMANCE_STARTED');

const PERFORMANCESTARTEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum PERFORMANCESTARTEDSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const PERFORMANCESTARTEDSideEnum(this.value);

final String value;

@override
String toString() => value;
}


