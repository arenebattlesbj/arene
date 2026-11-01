//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gift_send_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftSendDto {
  /// Returns a new [GiftSendDto] instance.
  GiftSendDto({

    required  this.giftId,

    required  this.side,

    required  this.idempotencyKey,
  });

  @JsonKey(
    
    name: r'giftId',
    required: true,
    includeIfNull: false,
  )


  final String giftId;



  @JsonKey(
    
    name: r'side',
    required: true,
    includeIfNull: false,
  )


  final GiftSendDtoSideEnum side;



  @JsonKey(
    
    name: r'idempotencyKey',
    required: true,
    includeIfNull: false,
  )


  final String idempotencyKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftSendDto &&
      other.giftId == giftId &&
      other.side == side &&
      other.idempotencyKey == idempotencyKey;

    @override
    int get hashCode =>
        giftId.hashCode +
        side.hashCode +
        idempotencyKey.hashCode;

  factory GiftSendDto.fromJson(Map<String, dynamic> json) => _$GiftSendDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GiftSendDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum GiftSendDtoSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const GiftSendDtoSideEnum(this.value);

final String value;

@override
String toString() => value;
}


