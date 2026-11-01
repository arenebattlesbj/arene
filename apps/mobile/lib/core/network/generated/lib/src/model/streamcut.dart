//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'streamcut.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class STREAMCUT {
  /// Returns a new [STREAMCUT] instance.
  STREAMCUT({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.side,

    required  this.reason,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final STREAMCUTTypeEnum type;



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


  final STREAMCUTSideEnum side;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is STREAMCUT &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.side == side &&
      other.reason == reason;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        side.hashCode +
        reason.hashCode;

  factory STREAMCUT.fromJson(Map<String, dynamic> json) => _$STREAMCUTFromJson(json);

  Map<String, dynamic> toJson() => _$STREAMCUTToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum STREAMCUTTypeEnum {
@JsonValue(r'STREAM_CUT')
STREAM_CUT(r'STREAM_CUT');

const STREAMCUTTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum STREAMCUTSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const STREAMCUTSideEnum(this.value);

final String value;

@override
String toString() => value;
}


