//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'duels_controller_pronostic201_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DuelsControllerPronostic201Response {
  /// Returns a new [DuelsControllerPronostic201Response] instance.
  DuelsControllerPronostic201Response({

    required  this.duelId,

    required  this.candidateId,

    required  this.recorded,
  });

  @JsonKey(
    
    name: r'duelId',
    required: true,
    includeIfNull: false,
  )


  final String duelId;



  @JsonKey(
    
    name: r'candidateId',
    required: true,
    includeIfNull: false,
  )


  final String candidateId;



  @JsonKey(
    
    name: r'recorded',
    required: true,
    includeIfNull: false,
  )


  final bool recorded;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DuelsControllerPronostic201Response &&
      other.duelId == duelId &&
      other.candidateId == candidateId &&
      other.recorded == recorded;

    @override
    int get hashCode =>
        duelId.hashCode +
        candidateId.hashCode +
        recorded.hashCode;

  factory DuelsControllerPronostic201Response.fromJson(Map<String, dynamic> json) => _$DuelsControllerPronostic201ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DuelsControllerPronostic201ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

