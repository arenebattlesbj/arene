//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'roundresumed.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ROUNDRESUMED {
  /// Returns a new [ROUNDRESUMED] instance.
  ROUNDRESUMED({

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


  final ROUNDRESUMEDTypeEnum type;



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
    bool operator ==(Object other) => identical(this, other) || other is ROUNDRESUMED &&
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

  factory ROUNDRESUMED.fromJson(Map<String, dynamic> json) => _$ROUNDRESUMEDFromJson(json);

  Map<String, dynamic> toJson() => _$ROUNDRESUMEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ROUNDRESUMEDTypeEnum {
@JsonValue(r'ROUND_RESUMED')
ROUND_RESUMED(r'ROUND_RESUMED');

const ROUNDRESUMEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


