//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'security_device_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SecurityDeviceResponse {
  /// Returns a new [SecurityDeviceResponse] instance.
  SecurityDeviceResponse({

    required  this.id,

    required  this.name,

    required  this.platform,

    required  this.firstSeenAt,

    required  this.lastSeenAt,

    required  this.current,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'platform',
    required: true,
    includeIfNull: false,
  )


  final String platform;



  @JsonKey(
    
    name: r'firstSeenAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime firstSeenAt;



  @JsonKey(
    
    name: r'lastSeenAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime lastSeenAt;



  @JsonKey(
    
    name: r'current',
    required: true,
    includeIfNull: false,
  )


  final bool current;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SecurityDeviceResponse &&
      other.id == id &&
      other.name == name &&
      other.platform == platform &&
      other.firstSeenAt == firstSeenAt &&
      other.lastSeenAt == lastSeenAt &&
      other.current == current;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        platform.hashCode +
        firstSeenAt.hashCode +
        lastSeenAt.hashCode +
        current.hashCode;

  factory SecurityDeviceResponse.fromJson(Map<String, dynamic> json) => _$SecurityDeviceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SecurityDeviceResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

