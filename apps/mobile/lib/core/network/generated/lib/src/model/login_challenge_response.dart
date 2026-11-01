//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_challenge_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoginChallengeResponse {
  /// Returns a new [LoginChallengeResponse] instance.
  LoginChallengeResponse({

    required  this.requiresTwoFactor,

    required  this.challengeId,

    required  this.emailMasked,
  });

  @JsonKey(
    
    name: r'requiresTwoFactor',
    required: true,
    includeIfNull: false,
  )


  final bool requiresTwoFactor;



  @JsonKey(
    
    name: r'challengeId',
    required: true,
    includeIfNull: false,
  )


  final String challengeId;



  @JsonKey(
    
    name: r'emailMasked',
    required: true,
    includeIfNull: false,
  )


  final String emailMasked;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoginChallengeResponse &&
      other.requiresTwoFactor == requiresTwoFactor &&
      other.challengeId == challengeId &&
      other.emailMasked == emailMasked;

    @override
    int get hashCode =>
        requiresTwoFactor.hashCode +
        challengeId.hashCode +
        emailMasked.hashCode;

  factory LoginChallengeResponse.fromJson(Map<String, dynamic> json) => _$LoginChallengeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoginChallengeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

