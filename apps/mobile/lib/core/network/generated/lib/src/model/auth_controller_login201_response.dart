//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/login_challenge_response.dart';
import 'package:arene_api_client/src/model/auth_tokens_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_controller_login201_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthControllerLogin201Response {
  /// Returns a new [AuthControllerLogin201Response] instance.
  AuthControllerLogin201Response({

    required  this.accessToken,

    required  this.refreshToken,

    required  this.expiresIn,

    required  this.requiresTwoFactor,

    required  this.challengeId,

    required  this.emailMasked,
  });

  @JsonKey(
    
    name: r'accessToken',
    required: true,
    includeIfNull: false,
  )


  final String accessToken;



  @JsonKey(
    
    name: r'refreshToken',
    required: true,
    includeIfNull: false,
  )


  final String refreshToken;



      /// Durée de validité du jeton d’accès, en secondes.
  @JsonKey(
    
    name: r'expiresIn',
    required: true,
    includeIfNull: false,
  )


  final int expiresIn;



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
    bool operator ==(Object other) => identical(this, other) || other is AuthControllerLogin201Response &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken &&
      other.expiresIn == expiresIn &&
      other.requiresTwoFactor == requiresTwoFactor &&
      other.challengeId == challengeId &&
      other.emailMasked == emailMasked;

    @override
    int get hashCode =>
        accessToken.hashCode +
        refreshToken.hashCode +
        expiresIn.hashCode +
        requiresTwoFactor.hashCode +
        challengeId.hashCode +
        emailMasked.hashCode;

  factory AuthControllerLogin201Response.fromJson(Map<String, dynamic> json) => _$AuthControllerLogin201ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AuthControllerLogin201ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

