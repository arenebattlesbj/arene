//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'verdictrevealed.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VERDICTREVEALED {
  /// Returns a new [VERDICTREVEALED] instance.
  VERDICTREVEALED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.verdictId,

    required  this.revealedAt,

    required  this.key,

    required  this.resultJson,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final VERDICTREVEALEDTypeEnum type;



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
    
    name: r'verdictId',
    required: true,
    includeIfNull: false,
  )


  final String verdictId;



  @JsonKey(
    
    name: r'revealedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime revealedAt;



  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'resultJson',
    required: true,
    includeIfNull: false,
  )


  final String resultJson;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VERDICTREVEALED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.verdictId == verdictId &&
      other.revealedAt == revealedAt &&
      other.key == key &&
      other.resultJson == resultJson;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        verdictId.hashCode +
        revealedAt.hashCode +
        key.hashCode +
        resultJson.hashCode;

  factory VERDICTREVEALED.fromJson(Map<String, dynamic> json) => _$VERDICTREVEALEDFromJson(json);

  Map<String, dynamic> toJson() => _$VERDICTREVEALEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum VERDICTREVEALEDTypeEnum {
@JsonValue(r'VERDICT_REVEALED')
VERDICT_REVEALED(r'VERDICT_REVEALED');

const VERDICTREVEALEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


