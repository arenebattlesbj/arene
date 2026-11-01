//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_preference_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationPreferenceDto {
  /// Returns a new [NotificationPreferenceDto] instance.
  NotificationPreferenceDto({

    required  this.category,

    required  this.pushEnabled,
  });

  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final NotificationPreferenceDtoCategoryEnum category;



  @JsonKey(
    
    name: r'pushEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool pushEnabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationPreferenceDto &&
      other.category == category &&
      other.pushEnabled == pushEnabled;

    @override
    int get hashCode =>
        category.hashCode +
        pushEnabled.hashCode;

  factory NotificationPreferenceDto.fromJson(Map<String, dynamic> json) => _$NotificationPreferenceDtoFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPreferenceDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum NotificationPreferenceDtoCategoryEnum {
@JsonValue(r'duel_verdict')
duelVerdict(r'duel_verdict'),
@JsonValue(r'decisive_vote')
decisiveVote(r'decisive_vote'),
@JsonValue(r'badge')
badge(r'badge'),
@JsonValue(r'challenge')
challenge(r'challenge'),
@JsonValue(r'follow')
follow(r'follow'),
@JsonValue(r'comment')
comment(r'comment'),
@JsonValue(r'live')
live(r'live'),
@JsonValue(r'moderation')
moderation(r'moderation');

const NotificationPreferenceDtoCategoryEnum(this.value);

final String value;

@override
String toString() => value;
}


