//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'creator_verification_request_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatorVerificationRequestResponse {
  /// Returns a new [CreatorVerificationRequestResponse] instance.
  CreatorVerificationRequestResponse({

    required  this.id,

    required  this.status,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final String status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatorVerificationRequestResponse &&
      other.id == id &&
      other.status == status;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode;

  factory CreatorVerificationRequestResponse.fromJson(Map<String, dynamic> json) => _$CreatorVerificationRequestResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreatorVerificationRequestResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

