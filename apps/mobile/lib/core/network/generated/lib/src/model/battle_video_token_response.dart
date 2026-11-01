//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_video_token_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleVideoTokenResponse {
  /// Returns a new [BattleVideoTokenResponse] instance.
  BattleVideoTokenResponse({

    required  this.appId,

    required  this.channelName,

    required  this.userAccount,

    required  this.token,

    required  this.role,

    required  this.expiresAt,
  });

  @JsonKey(
    
    name: r'appId',
    required: true,
    includeIfNull: false,
  )


  final String appId;



  @JsonKey(
    
    name: r'channelName',
    required: true,
    includeIfNull: false,
  )


  final String channelName;



  @JsonKey(
    
    name: r'userAccount',
    required: true,
    includeIfNull: false,
  )


  final String userAccount;



  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  )


  final BattleVideoTokenResponseRoleEnum role;



  @JsonKey(
    
    name: r'expiresAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime expiresAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BattleVideoTokenResponse &&
      other.appId == appId &&
      other.channelName == channelName &&
      other.userAccount == userAccount &&
      other.token == token &&
      other.role == role &&
      other.expiresAt == expiresAt;

    @override
    int get hashCode =>
        appId.hashCode +
        channelName.hashCode +
        userAccount.hashCode +
        token.hashCode +
        role.hashCode +
        expiresAt.hashCode;

  factory BattleVideoTokenResponse.fromJson(Map<String, dynamic> json) => _$BattleVideoTokenResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BattleVideoTokenResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum BattleVideoTokenResponseRoleEnum {
@JsonValue(r'publisher')
publisher(r'publisher'),
@JsonValue(r'subscriber')
subscriber(r'subscriber');

const BattleVideoTokenResponseRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


