//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'verdictsealed.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VERDICTSEALED {
  /// Returns a new [VERDICTSEALED] instance.
  VERDICTSEALED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.verdictId,

    required  this.revealAt,

    required  this.nonce,

    required  this.ciphertext,

    required  this.authTag,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final VERDICTSEALEDTypeEnum type;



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
    
    name: r'revealAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime revealAt;



  @JsonKey(
    
    name: r'nonce',
    required: true,
    includeIfNull: false,
  )


  final String nonce;



  @JsonKey(
    
    name: r'ciphertext',
    required: true,
    includeIfNull: false,
  )


  final String ciphertext;



  @JsonKey(
    
    name: r'authTag',
    required: true,
    includeIfNull: false,
  )


  final String authTag;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VERDICTSEALED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.verdictId == verdictId &&
      other.revealAt == revealAt &&
      other.nonce == nonce &&
      other.ciphertext == ciphertext &&
      other.authTag == authTag;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        verdictId.hashCode +
        revealAt.hashCode +
        nonce.hashCode +
        ciphertext.hashCode +
        authTag.hashCode;

  factory VERDICTSEALED.fromJson(Map<String, dynamic> json) => _$VERDICTSEALEDFromJson(json);

  Map<String, dynamic> toJson() => _$VERDICTSEALEDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum VERDICTSEALEDTypeEnum {
@JsonValue(r'VERDICT_SEALED')
VERDICT_SEALED(r'VERDICT_SEALED');

const VERDICTSEALEDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


