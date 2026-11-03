//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'duel_candidate_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DuelCandidateResponse {
  /// Returns a new [DuelCandidateResponse] instance.
  DuelCandidateResponse({

    required  this.id,

    required  this.name,

    required  this.camp,

    required  this.campName,

    required  this.campColorId,

    required  this.profilePictureUrl,

    required  this.media,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'camp',
    required: true,
    includeIfNull: false,
  )


  final DuelCandidateResponseCampEnum camp;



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


  final String campColorId;



  @JsonKey(
    
    name: r'profilePictureUrl',
    required: true,
    includeIfNull: true,
  )


  final String? profilePictureUrl;



  @JsonKey(
    
    name: r'media',
    required: true,
    includeIfNull: true,
  )


  final Map<String, Object>? media;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DuelCandidateResponse &&
      other.id == id &&
      other.name == name &&
      other.camp == camp &&
      other.campName == campName &&
      other.campColorId == campColorId &&
      other.profilePictureUrl == profilePictureUrl &&
      other.media == media;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        camp.hashCode +
        campName.hashCode +
        campColorId.hashCode +
        (profilePictureUrl == null ? 0 : profilePictureUrl.hashCode) +
        (media == null ? 0 : media.hashCode);

  factory DuelCandidateResponse.fromJson(Map<String, dynamic> json) => _$DuelCandidateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DuelCandidateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum DuelCandidateResponseCampEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const DuelCandidateResponseCampEnum(this.value);

final String value;

@override
String toString() => value;
}


