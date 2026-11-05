//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notifications_controller_unread_count200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationsControllerUnreadCount200Response {
  /// Returns a new [NotificationsControllerUnreadCount200Response] instance.
  NotificationsControllerUnreadCount200Response({

     this.count,
  });

          // minimum: 0
  @JsonKey(
    
    name: r'count',
    required: false,
    includeIfNull: false,
  )


  final int? count;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationsControllerUnreadCount200Response &&
      other.count == count;

    @override
    int get hashCode =>
        count.hashCode;

  factory NotificationsControllerUnreadCount200Response.fromJson(Map<String, dynamic> json) => _$NotificationsControllerUnreadCount200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationsControllerUnreadCount200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

