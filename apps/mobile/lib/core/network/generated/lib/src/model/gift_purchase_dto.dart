//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gift_purchase_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftPurchaseDto {
  /// Returns a new [GiftPurchaseDto] instance.
  GiftPurchaseDto({

    required  this.giftId,

    required  this.idempotencyKey,
  });

  @JsonKey(
    
    name: r'giftId',
    required: true,
    includeIfNull: false,
  )


  final String giftId;



  @JsonKey(
    
    name: r'idempotencyKey',
    required: true,
    includeIfNull: false,
  )


  final String idempotencyKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftPurchaseDto &&
      other.giftId == giftId &&
      other.idempotencyKey == idempotencyKey;

    @override
    int get hashCode =>
        giftId.hashCode +
        idempotencyKey.hashCode;

  factory GiftPurchaseDto.fromJson(Map<String, dynamic> json) => _$GiftPurchaseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GiftPurchaseDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

