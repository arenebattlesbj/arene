//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'security_alert_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SecurityAlertResponse {
  /// Returns a new [SecurityAlertResponse] instance.
  SecurityAlertResponse({

    required  this.id,

    required  this.deviceName,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'deviceName',
    required: true,
    includeIfNull: false,
  )


  final String deviceName;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SecurityAlertResponse &&
      other.id == id &&
      other.deviceName == deviceName &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        deviceName.hashCode +
        createdAt.hashCode;

  factory SecurityAlertResponse.fromJson(Map<String, dynamic> json) => _$SecurityAlertResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SecurityAlertResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

