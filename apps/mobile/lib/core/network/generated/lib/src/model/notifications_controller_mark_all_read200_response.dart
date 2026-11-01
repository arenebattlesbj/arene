//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notifications_controller_mark_all_read200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationsControllerMarkAllRead200Response {
  /// Returns a new [NotificationsControllerMarkAllRead200Response] instance.
  NotificationsControllerMarkAllRead200Response({

     this.updated,
  });

  @JsonKey(
    
    name: r'updated',
    required: false,
    includeIfNull: false,
  )


  final int? updated;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationsControllerMarkAllRead200Response &&
      other.updated == updated;

    @override
    int get hashCode =>
        updated.hashCode;

  factory NotificationsControllerMarkAllRead200Response.fromJson(Map<String, dynamic> json) => _$NotificationsControllerMarkAllRead200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationsControllerMarkAllRead200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

