//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'title_catalog_item_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TitleCatalogItemResponse {
  /// Returns a new [TitleCatalogItemResponse] instance.
  TitleCatalogItemResponse({

    required  this.code,

    required  this.name,

    required  this.family,

    required  this.selected,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'family',
    required: true,
    includeIfNull: false,
  )


  final TitleCatalogItemResponseFamilyEnum family;



  @JsonKey(
    
    name: r'selected',
    required: true,
    includeIfNull: false,
  )


  final bool selected;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TitleCatalogItemResponse &&
      other.code == code &&
      other.name == name &&
      other.family == family &&
      other.selected == selected;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode +
        family.hashCode +
        selected.hashCode;

  factory TitleCatalogItemResponse.fromJson(Map<String, dynamic> json) => _$TitleCatalogItemResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TitleCatalogItemResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum TitleCatalogItemResponseFamilyEnum {
@JsonValue(r'creator')
creator(r'creator'),
@JsonValue(r'voter')
voter(r'voter'),
@JsonValue(r'tribe')
tribe(r'tribe');

const TitleCatalogItemResponseFamilyEnum(this.value);

final String value;

@override
String toString() => value;
}


