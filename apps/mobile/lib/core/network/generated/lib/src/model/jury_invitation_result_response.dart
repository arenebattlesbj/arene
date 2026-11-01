//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'jury_invitation_result_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class JuryInvitationResultResponse {
  /// Returns a new [JuryInvitationResultResponse] instance.
  JuryInvitationResultResponse({

    required  this.status,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final JuryInvitationResultResponseStatusEnum status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is JuryInvitationResultResponse &&
      other.status == status;

    @override
    int get hashCode =>
        status.hashCode;

  factory JuryInvitationResultResponse.fromJson(Map<String, dynamic> json) => _$JuryInvitationResultResponseFromJson(json);

  Map<String, dynamic> toJson() => _$JuryInvitationResultResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum JuryInvitationResultResponseStatusEnum {
@JsonValue(r'accepted')
accepted(r'accepted'),
@JsonValue(r'declined')
declined(r'declined');

const JuryInvitationResultResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


