//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_live_camp_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicLiveCampResponse {
  /// Returns a new [PublicLiveCampResponse] instance.
  PublicLiveCampResponse({

    required  this.creatorName,

    required  this.campName,

    required  this.campColorId,
  });

  @JsonKey(
    
    name: r'creatorName',
    required: true,
    includeIfNull: false,
  )


  final String creatorName;



  @JsonKey(
    
    name: r'campName',
    required: true,
    includeIfNull: false,
  )


  final String campName;



  @JsonKey(
    
    name: r'campColorId',
    required: true,
    includeIfNull: false,
  )


  final PublicLiveCampResponseCampColorIdEnum campColorId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicLiveCampResponse &&
      other.creatorName == creatorName &&
      other.campName == campName &&
      other.campColorId == campColorId;

    @override
    int get hashCode =>
        creatorName.hashCode +
        campName.hashCode +
        campColorId.hashCode;

  factory PublicLiveCampResponse.fromJson(Map<String, dynamic> json) => _$PublicLiveCampResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PublicLiveCampResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PublicLiveCampResponseCampColorIdEnum {
@JsonValue(r'lagoon')
lagoon(r'lagoon'),
@JsonValue(r'electric_blue')
electricBlue(r'electric_blue'),
@JsonValue(r'jade')
jade(r'jade'),
@JsonValue(r'violet')
violet(r'violet'),
@JsonValue(r'rose')
rose(r'rose'),
@JsonValue(r'coral')
coral(r'coral'),
@JsonValue(r'turquoise')
turquoise(r'turquoise'),
@JsonValue(r'citron')
citron(r'citron');

const PublicLiveCampResponseCampColorIdEnum(this.value);

final String value;

@override
String toString() => value;
}


