//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'momenttriggered.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MOMENTTRIGGERED {
  /// Returns a new [MOMENTTRIGGERED] instance.
  MOMENTTRIGGERED({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.moment,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final MOMENTTRIGGEREDTypeEnum type;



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
    
    name: r'moment',
    required: true,
    includeIfNull: false,
  )


  final MOMENTTRIGGEREDMomentEnum moment;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MOMENTTRIGGERED &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.moment == moment;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        moment.hashCode;

  factory MOMENTTRIGGERED.fromJson(Map<String, dynamic> json) => _$MOMENTTRIGGEREDFromJson(json);

  Map<String, dynamic> toJson() => _$MOMENTTRIGGEREDToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MOMENTTRIGGEREDTypeEnum {
@JsonValue(r'MOMENT_TRIGGERED')
MOMENT_TRIGGERED(r'MOMENT_TRIGGERED');

const MOMENTTRIGGEREDTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MOMENTTRIGGEREDMomentEnum {
@JsonValue(r'CREATORS_ENTRANCE')
CREATORS_ENTRANCE(r'CREATORS_ENTRANCE'),
@JsonValue(r'FINAL_COUNTDOWN')
FINAL_COUNTDOWN(r'FINAL_COUNTDOWN'),
@JsonValue(r'TRUTH')
TRUTH(r'TRUTH');

const MOMENTTRIGGEREDMomentEnum(this.value);

final String value;

@override
String toString() => value;
}


