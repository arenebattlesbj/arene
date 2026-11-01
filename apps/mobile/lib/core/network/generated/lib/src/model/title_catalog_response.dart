//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/title_catalog_item_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'title_catalog_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TitleCatalogResponse {
  /// Returns a new [TitleCatalogResponse] instance.
  TitleCatalogResponse({

    required  this.items,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<TitleCatalogItemResponse> items;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TitleCatalogResponse &&
      other.items == items;

    @override
    int get hashCode =>
        items.hashCode;

  factory TitleCatalogResponse.fromJson(Map<String, dynamic> json) => _$TitleCatalogResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TitleCatalogResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

