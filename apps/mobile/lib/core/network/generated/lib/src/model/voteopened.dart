//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'voteopened.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VOTEOPENED {
  /// Returns a new [VOTEOPENED] instance.
  VOTEOPENED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.round,

    required  this.closesAt,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final VOTEOPENEDTypeEnum type;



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
    
    name: r'closesAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime closesAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VOTEOPENED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.round == round &&
      other.closesAt == closesAt;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        round.hashCode +
        closesAt.hashCode;

  factory VOTEOPENED.fromJson(Map<String, dynamic> json) => _$VOTEOPENEDFromJson(json);

  Map<String, dynamic> toJson() => _$VOTEOPENEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum VOTEOPENEDTypeEnum {
@JsonValue(r'VOTE_OPENED')
VOTE_OPENED(r'VOTE_OPENED');

const VOTEOPENEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


