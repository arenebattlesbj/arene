//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'search_controller_page200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SearchControllerPage200Response {
  /// Returns a new [SearchControllerPage200Response] instance.
  SearchControllerPage200Response({

     this.items,

     this.nextCursor,
  });

  @JsonKey(
    
    name: r'items',
    required: false,
    includeIfNull: false,
  )


  final List<Map<String, Object>>? items;



  @JsonKey(
    
    name: r'nextCursor',
    required: false,
    includeIfNull: false,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SearchControllerPage200Response &&
      other.items == items &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory SearchControllerPage200Response.fromJson(Map<String, dynamic> json) => _$SearchControllerPage200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SearchControllerPage200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

