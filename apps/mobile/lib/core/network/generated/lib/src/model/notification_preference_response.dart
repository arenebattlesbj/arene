//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_preference_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationPreferenceResponse {
  /// Returns a new [NotificationPreferenceResponse] instance.
  NotificationPreferenceResponse({

    required  this.category,

    required  this.pushEnabled,
  });

  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final NotificationPreferenceResponseCategoryEnum category;



  @JsonKey(
    
    name: r'pushEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool pushEnabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationPreferenceResponse &&
      other.category == category &&
      other.pushEnabled == pushEnabled;

    @override
    int get hashCode =>
        category.hashCode +
        pushEnabled.hashCode;

  factory NotificationPreferenceResponse.fromJson(Map<String, dynamic> json) => _$NotificationPreferenceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPreferenceResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum NotificationPreferenceResponseCategoryEnum {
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

const NotificationPreferenceResponseCategoryEnum(this.value);

final String value;

@override
String toString() => value;
}


