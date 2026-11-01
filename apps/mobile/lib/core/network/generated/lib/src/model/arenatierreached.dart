//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'arenatierreached.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ARENATIERREACHED {
  /// Returns a new [ARENATIERREACHED] instance.
  ARENATIERREACHED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.side,

    required  this.tier,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ARENATIERREACHEDTypeEnum type;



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


  final ARENATIERREACHEDSideEnum side;



  @JsonKey(
    
    name: r'tier',
    required: true,
    includeIfNull: false,
  )


  final int tier;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ARENATIERREACHED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.side == side &&
      other.tier == tier;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        side.hashCode +
        tier.hashCode;

  factory ARENATIERREACHED.fromJson(Map<String, dynamic> json) => _$ARENATIERREACHEDFromJson(json);

  Map<String, dynamic> toJson() => _$ARENATIERREACHEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ARENATIERREACHEDTypeEnum {
@JsonValue(r'ARENA_TIER_REACHED')
ARENA_TIER_REACHED(r'ARENA_TIER_REACHED');

const ARENATIERREACHEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum ARENATIERREACHEDSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const ARENATIERREACHEDSideEnum(this.value);

final String value;

@override
String toString() => value;
}


