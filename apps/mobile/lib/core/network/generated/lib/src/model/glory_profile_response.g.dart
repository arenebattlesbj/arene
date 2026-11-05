// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'glory_profile_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GloryProfileResponseCWProxy {
  GloryProfileResponse flair(num flair);

  GloryProfileResponse decisiveVotes(num decisiveVotes);

  GloryProfileResponse streak(GloryStreakResponse streak);

  GloryProfileResponse freezes(num freezes);

  GloryProfileResponse awards(List<GloryAwardResponse> awards);

  GloryProfileResponse badges(List<GloryBadgeResponse> badges);

  GloryProfileResponse selectedTitle(String? selectedTitle);

  GloryProfileResponse pendingJuryInvitations(
    List<JuryInvitationResponse> pendingJuryInvitations,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryProfileResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryProfileResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryProfileResponse call({
    num flair,
    num decisiveVotes,
    GloryStreakResponse streak,
    num freezes,
    List<GloryAwardResponse> awards,
    List<GloryBadgeResponse> badges,
    String? selectedTitle,
    List<JuryInvitationResponse> pendingJuryInvitations,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGloryProfileResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGloryProfileResponse.copyWith.fieldName(...)`
class _$GloryProfileResponseCWProxyImpl
    implements _$GloryProfileResponseCWProxy {
  const _$GloryProfileResponseCWProxyImpl(this._value);

  final GloryProfileResponse _value;

  @override
  GloryProfileResponse flair(num flair) => this(flair: flair);

  @override
  GloryProfileResponse decisiveVotes(num decisiveVotes) =>
      this(decisiveVotes: decisiveVotes);

  @override
  GloryProfileResponse streak(GloryStreakResponse streak) =>
      this(streak: streak);

  @override
  GloryProfileResponse freezes(num freezes) => this(freezes: freezes);

  @override
  GloryProfileResponse awards(List<GloryAwardResponse> awards) =>
      this(awards: awards);

  @override
  GloryProfileResponse badges(List<GloryBadgeResponse> badges) =>
      this(badges: badges);

  @override
  GloryProfileResponse selectedTitle(String? selectedTitle) =>
      this(selectedTitle: selectedTitle);

  @override
  GloryProfileResponse pendingJuryInvitations(
    List<JuryInvitationResponse> pendingJuryInvitations,
  ) => this(pendingJuryInvitations: pendingJuryInvitations);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryProfileResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryProfileResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryProfileResponse call({
    Object? flair = const $CopyWithPlaceholder(),
    Object? decisiveVotes = const $CopyWithPlaceholder(),
    Object? streak = const $CopyWithPlaceholder(),
    Object? freezes = const $CopyWithPlaceholder(),
    Object? awards = const $CopyWithPlaceholder(),
    Object? badges = const $CopyWithPlaceholder(),
    Object? selectedTitle = const $CopyWithPlaceholder(),
    Object? pendingJuryInvitations = const $CopyWithPlaceholder(),
  }) {
    return GloryProfileResponse(
      flair: flair == const $CopyWithPlaceholder()
          ? _value.flair
          // ignore: cast_nullable_to_non_nullable
          : flair as num,
      decisiveVotes: decisiveVotes == const $CopyWithPlaceholder()
          ? _value.decisiveVotes
          // ignore: cast_nullable_to_non_nullable
          : decisiveVotes as num,
      streak: streak == const $CopyWithPlaceholder()
          ? _value.streak
          // ignore: cast_nullable_to_non_nullable
          : streak as GloryStreakResponse,
      freezes: freezes == const $CopyWithPlaceholder()
          ? _value.freezes
          // ignore: cast_nullable_to_non_nullable
          : freezes as num,
      awards: awards == const $CopyWithPlaceholder()
          ? _value.awards
          // ignore: cast_nullable_to_non_nullable
          : awards as List<GloryAwardResponse>,
      badges: badges == const $CopyWithPlaceholder()
          ? _value.badges
          // ignore: cast_nullable_to_non_nullable
          : badges as List<GloryBadgeResponse>,
      selectedTitle: selectedTitle == const $CopyWithPlaceholder()
          ? _value.selectedTitle
          // ignore: cast_nullable_to_non_nullable
          : selectedTitle as String?,
      pendingJuryInvitations:
          pendingJuryInvitations == const $CopyWithPlaceholder()
          ? _value.pendingJuryInvitations
          // ignore: cast_nullable_to_non_nullable
          : pendingJuryInvitations as List<JuryInvitationResponse>,
    );
  }
}

extension $GloryProfileResponseCopyWith on GloryProfileResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGloryProfileResponse.copyWith(...)` or like so:`instanceOfGloryProfileResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GloryProfileResponseCWProxy get copyWith =>
      _$GloryProfileResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GloryProfileResponse _$GloryProfileResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GloryProfileResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'flair',
      'decisiveVotes',
      'streak',
      'freezes',
      'awards',
      'badges',
      'selectedTitle',
      'pendingJuryInvitations',
    ],
  );
  final val = GloryProfileResponse(
    flair: $checkedConvert('flair', (v) => v as num),
    decisiveVotes: $checkedConvert('decisiveVotes', (v) => v as num),
    streak: $checkedConvert(
      'streak',
      (v) => GloryStreakResponse.fromJson(v as Map<String, dynamic>),
    ),
    freezes: $checkedConvert('freezes', (v) => v as num),
    awards: $checkedConvert(
      'awards',
      (v) => (v as List<dynamic>)
          .map((e) => GloryAwardResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    badges: $checkedConvert(
      'badges',
      (v) => (v as List<dynamic>)
          .map((e) => GloryBadgeResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    selectedTitle: $checkedConvert('selectedTitle', (v) => v as String?),
    pendingJuryInvitations: $checkedConvert(
      'pendingJuryInvitations',
      (v) => (v as List<dynamic>)
          .map(
            (e) => JuryInvitationResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$GloryProfileResponseToJson(
  GloryProfileResponse instance,
) => <String, dynamic>{
  'flair': instance.flair,
  'decisiveVotes': instance.decisiveVotes,
  'streak': instance.streak.toJson(),
  'freezes': instance.freezes,
  'awards': instance.awards.map((e) => e.toJson()).toList(),
  'badges': instance.badges.map((e) => e.toJson()).toList(),
  'selectedTitle': instance.selectedTitle,
  'pendingJuryInvitations': instance.pendingJuryInvitations
      .map((e) => e.toJson())
      .toList(),
};
