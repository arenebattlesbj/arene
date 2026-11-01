//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'jury_invitation_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class JuryInvitationResponse {
  /// Returns a new [JuryInvitationResponse] instance.
  JuryInvitationResponse({

    required  this.invitationId,

    required  this.battleId,

    required  this.invitedAt,
  });

  @JsonKey(
    
    name: r'invitationId',
    required: true,
    includeIfNull: false,
  )


  final String invitationId;



  @JsonKey(
    
    name: r'battleId',
    required: true,
    includeIfNull: false,
  )


  final String battleId;



  @JsonKey(
    
    name: r'invitedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime invitedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is JuryInvitationResponse &&
      other.invitationId == invitationId &&
      other.battleId == battleId &&
      other.invitedAt == invitedAt;

    @override
    int get hashCode =>
        invitationId.hashCode +
        battleId.hashCode +
        invitedAt.hashCode;

  factory JuryInvitationResponse.fromJson(Map<String, dynamic> json) => _$JuryInvitationResponseFromJson(json);

  Map<String, dynamic> toJson() => _$JuryInvitationResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

