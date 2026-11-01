//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_truth_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleTruthResponse {
  /// Returns a new [BattleTruthResponse] instance.
  BattleTruthResponse({

    required  this.verdictId,
  });

  @JsonKey(
    
    name: r'verdictId',
    required: true,
    includeIfNull: false,
  )


  final String verdictId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BattleTruthResponse &&
      other.verdictId == verdictId;

    @override
    int get hashCode =>
        verdictId.hashCode;

  factory BattleTruthResponse.fromJson(Map<String, dynamic> json) => _$BattleTruthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BattleTruthResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

