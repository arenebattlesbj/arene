//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'glory_badge_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GloryBadgeResponse {
  /// Returns a new [GloryBadgeResponse] instance.
  GloryBadgeResponse({

    required  this.code,

    required  this.family,

    required  this.name,

    required  this.condition,

    required  this.earned,

    required  this.rarityPercent,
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


  final GloryBadgeResponseFamilyEnum family;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'condition',
    required: true,
    includeIfNull: false,
  )


  final String condition;



  @JsonKey(
    
    name: r'earned',
    required: true,
    includeIfNull: false,
  )


  final bool earned;



      /// Part des détenteurs, arrondie à un chiffre.
  @JsonKey(
    
    name: r'rarityPercent',
    required: true,
    includeIfNull: true,
  )


  final num? rarityPercent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GloryBadgeResponse &&
      other.code == code &&
      other.family == family &&
      other.name == name &&
      other.condition == condition &&
      other.earned == earned &&
      other.rarityPercent == rarityPercent;

    @override
    int get hashCode =>
        code.hashCode +
        family.hashCode +
        name.hashCode +
        condition.hashCode +
        earned.hashCode +
        (rarityPercent == null ? 0 : rarityPercent.hashCode);

  factory GloryBadgeResponse.fromJson(Map<String, dynamic> json) => _$GloryBadgeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GloryBadgeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum GloryBadgeResponseFamilyEnum {
@JsonValue(r'creator')
creator(r'creator'),
@JsonValue(r'voter')
voter(r'voter'),
@JsonValue(r'tribe')
tribe(r'tribe');

const GloryBadgeResponseFamilyEnum(this.value);

final String value;

@override
String toString() => value;
}


