//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'register_push_token_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegisterPushTokenDto {
  /// Returns a new [RegisterPushTokenDto] instance.
  RegisterPushTokenDto({

    required  this.token,
  });

  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RegisterPushTokenDto &&
      other.token == token;

    @override
    int get hashCode =>
        token.hashCode;

  factory RegisterPushTokenDto.fromJson(Map<String, dynamic> json) => _$RegisterPushTokenDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterPushTokenDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

