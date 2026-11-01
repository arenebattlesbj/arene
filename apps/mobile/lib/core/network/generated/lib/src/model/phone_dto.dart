//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'phone_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PhoneDto {
  /// Returns a new [PhoneDto] instance.
  PhoneDto({

     this.phone,
  });

  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final Object? phone;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PhoneDto &&
      other.phone == phone;

    @override
    int get hashCode =>
        (phone == null ? 0 : phone.hashCode);

  factory PhoneDto.fromJson(Map<String, dynamic> json) => _$PhoneDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PhoneDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

