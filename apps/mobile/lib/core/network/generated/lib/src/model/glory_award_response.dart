//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'glory_award_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GloryAwardResponse {
  /// Returns a new [GloryAwardResponse] instance.
  GloryAwardResponse({

    required  this.code,

    required  this.kind,

    required  this.family,

    required  this.name,

    required  this.condition,

    required  this.awardedAt,

    required  this.seasonKey,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final GloryAwardResponseKindEnum kind;



  @JsonKey(
    
    name: r'family',
    required: true,
    includeIfNull: false,
  )


  final GloryAwardResponseFamilyEnum family;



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
    
    name: r'awardedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime awardedAt;



  @JsonKey(
    
    name: r'seasonKey',
    required: true,
    includeIfNull: false,
  )


  final String seasonKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GloryAwardResponse &&
      other.code == code &&
      other.kind == kind &&
      other.family == family &&
      other.name == name &&
      other.condition == condition &&
      other.awardedAt == awardedAt &&
      other.seasonKey == seasonKey;

    @override
    int get hashCode =>
        code.hashCode +
        kind.hashCode +
        family.hashCode +
        name.hashCode +
        condition.hashCode +
        awardedAt.hashCode +
        seasonKey.hashCode;

  factory GloryAwardResponse.fromJson(Map<String, dynamic> json) => _$GloryAwardResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GloryAwardResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum GloryAwardResponseKindEnum {
@JsonValue(r'badge')
badge(r'badge'),
@JsonValue(r'trophy')
trophy(r'trophy'),
@JsonValue(r'title')
title(r'title');

const GloryAwardResponseKindEnum(this.value);

final String value;

@override
String toString() => value;
}


enum GloryAwardResponseFamilyEnum {
@JsonValue(r'creator')
creator(r'creator'),
@JsonValue(r'voter')
voter(r'voter'),
@JsonValue(r'tribe')
tribe(r'tribe');

const GloryAwardResponseFamilyEnum(this.value);

final String value;

@override
String toString() => value;
}


