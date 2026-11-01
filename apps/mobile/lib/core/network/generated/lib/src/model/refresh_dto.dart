//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'refresh_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RefreshDto {
  /// Returns a new [RefreshDto] instance.
  RefreshDto({

    required  this.refreshToken,

    required  this.deviceKey,
  });

  @JsonKey(
    
    name: r'refreshToken',
    required: true,
    includeIfNull: false,
  )


  final String refreshToken;



  @JsonKey(
    
    name: r'deviceKey',
    required: true,
    includeIfNull: false,
  )


  final String deviceKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RefreshDto &&
      other.refreshToken == refreshToken &&
      other.deviceKey == deviceKey;

    @override
    int get hashCode =>
        refreshToken.hashCode +
        deviceKey.hashCode;

  factory RefreshDto.fromJson(Map<String, dynamic> json) => _$RefreshDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RefreshDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

