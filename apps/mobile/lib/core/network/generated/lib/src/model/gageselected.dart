//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gageselected.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GAGESELECTED {
  /// Returns a new [GAGESELECTED] instance.
  GAGESELECTED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.label,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final GAGESELECTEDTypeEnum type;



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
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GAGESELECTED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.label == label;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        label.hashCode;

  factory GAGESELECTED.fromJson(Map<String, dynamic> json) => _$GAGESELECTEDFromJson(json);

  Map<String, dynamic> toJson() => _$GAGESELECTEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum GAGESELECTEDTypeEnum {
@JsonValue(r'GAGE_SELECTED')
GAGE_SELECTED(r'GAGE_SELECTED');

const GAGESELECTEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


