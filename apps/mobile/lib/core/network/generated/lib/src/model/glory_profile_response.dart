//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/glory_award_response.dart';
import 'package:arene_api_client/src/model/glory_streak_response.dart';
import 'package:arene_api_client/src/model/jury_invitation_response.dart';
import 'package:arene_api_client/src/model/glory_badge_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'glory_profile_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GloryProfileResponse {
  /// Returns a new [GloryProfileResponse] instance.
  GloryProfileResponse({

    required  this.flair,

    required  this.decisiveVotes,

    required  this.streak,

    required  this.freezes,

    required  this.awards,

    required  this.badges,

    required  this.selectedTitle,

    required  this.pendingJuryInvitations,
  });

          // minimum: 0
  @JsonKey(
    
    name: r'flair',
    required: true,
    includeIfNull: false,
  )


  final num flair;



          // minimum: 0
  @JsonKey(
    
    name: r'decisiveVotes',
    required: true,
    includeIfNull: false,
  )


  final num decisiveVotes;



  @JsonKey(
    
    name: r'streak',
    required: true,
    includeIfNull: false,
  )


  final GloryStreakResponse streak;



          // minimum: 0
          // maximum: 2
  @JsonKey(
    
    name: r'freezes',
    required: true,
    includeIfNull: false,
  )


  final num freezes;



  @JsonKey(
    
    name: r'awards',
    required: true,
    includeIfNull: false,
  )


  final List<GloryAwardResponse> awards;



  @JsonKey(
    
    name: r'badges',
    required: true,
    includeIfNull: false,
  )


  final List<GloryBadgeResponse> badges;



  @JsonKey(
    
    name: r'selectedTitle',
    required: true,
    includeIfNull: true,
  )


  final String? selectedTitle;



  @JsonKey(
    
    name: r'pendingJuryInvitations',
    required: true,
    includeIfNull: false,
  )


  final List<JuryInvitationResponse> pendingJuryInvitations;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GloryProfileResponse &&
      other.flair == flair &&
      other.decisiveVotes == decisiveVotes &&
      other.streak == streak &&
      other.freezes == freezes &&
      other.awards == awards &&
      other.badges == badges &&
      other.selectedTitle == selectedTitle &&
      other.pendingJuryInvitations == pendingJuryInvitations;

    @override
    int get hashCode =>
        flair.hashCode +
        decisiveVotes.hashCode +
        streak.hashCode +
        freezes.hashCode +
        awards.hashCode +
        badges.hashCode +
        (selectedTitle == null ? 0 : selectedTitle.hashCode) +
        pendingJuryInvitations.hashCode;

  factory GloryProfileResponse.fromJson(Map<String, dynamic> json) => _$GloryProfileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GloryProfileResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

