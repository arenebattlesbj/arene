//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_challenge_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoginChallengeDto {
  /// Returns a new [LoginChallengeDto] instance.
  LoginChallengeDto({

    required  this.challengeId,

    required  this.code,
  });

  @JsonKey(
    
    name: r'challengeId',
    required: true,
    includeIfNull: false,
  )


  final String challengeId;



  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoginChallengeDto &&
      other.challengeId == challengeId &&
      other.code == code;

    @override
    int get hashCode =>
        challengeId.hashCode +
        code.hashCode;

  factory LoginChallengeDto.fromJson(Map<String, dynamic> json) => _$LoginChallengeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LoginChallengeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

