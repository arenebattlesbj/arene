//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'earned_verdict_badge_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EarnedVerdictBadgeResponse {
  /// Returns a new [EarnedVerdictBadgeResponse] instance.
  EarnedVerdictBadgeResponse({

    required  this.code,

    required  this.family,

    required  this.name,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'family',
    required: true,
    includeIfNull: false,
  )


  final String family;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EarnedVerdictBadgeResponse &&
      other.code == code &&
      other.family == family &&
      other.name == name;

    @override
    int get hashCode =>
        code.hashCode +
        family.hashCode +
        name.hashCode;

  factory EarnedVerdictBadgeResponse.fromJson(Map<String, dynamic> json) => _$EarnedVerdictBadgeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$EarnedVerdictBadgeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

