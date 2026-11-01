//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'creator_verification_state_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatorVerificationStateResponse {
  /// Returns a new [CreatorVerificationStateResponse] instance.
  CreatorVerificationStateResponse({

    required  this.status,

    required  this.refusalReason,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final CreatorVerificationStateResponseStatusEnum status;



  @JsonKey(
    
    name: r'refusalReason',
    required: true,
    includeIfNull: true,
  )


  final String? refusalReason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatorVerificationStateResponse &&
      other.status == status &&
      other.refusalReason == refusalReason;

    @override
    int get hashCode =>
        status.hashCode +
        (refusalReason == null ? 0 : refusalReason.hashCode);

  factory CreatorVerificationStateResponse.fromJson(Map<String, dynamic> json) => _$CreatorVerificationStateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreatorVerificationStateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreatorVerificationStateResponseStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'verified')
verified(r'verified'),
@JsonValue(r'refused')
refused(r'refused'),
@JsonValue(r'none')
none(r'none');

const CreatorVerificationStateResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


