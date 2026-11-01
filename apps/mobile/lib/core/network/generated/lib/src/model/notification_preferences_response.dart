//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/notification_preference_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_preferences_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationPreferencesResponse {
  /// Returns a new [NotificationPreferencesResponse] instance.
  NotificationPreferencesResponse({

    required  this.items,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<NotificationPreferenceResponse> items;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationPreferencesResponse &&
      other.items == items;

    @override
    int get hashCode =>
        items.hashCode;

  factory NotificationPreferencesResponse.fromJson(Map<String, dynamic> json) => _$NotificationPreferencesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPreferencesResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

