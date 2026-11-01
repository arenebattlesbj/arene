//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notifications_controller_mark_read200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationsControllerMarkRead200Response {
  /// Returns a new [NotificationsControllerMarkRead200Response] instance.
  NotificationsControllerMarkRead200Response({

     this.read,
  });

  @JsonKey(
    
    name: r'read',
    required: false,
    includeIfNull: false,
  )


  final bool? read;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationsControllerMarkRead200Response &&
      other.read == read;

    @override
    int get hashCode =>
        read.hashCode;

  factory NotificationsControllerMarkRead200Response.fromJson(Map<String, dynamic> json) => _$NotificationsControllerMarkRead200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationsControllerMarkRead200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

