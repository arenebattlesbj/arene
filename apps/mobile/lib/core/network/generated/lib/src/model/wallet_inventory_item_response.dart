//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'wallet_inventory_item_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WalletInventoryItemResponse {
  /// Returns a new [WalletInventoryItemResponse] instance.
  WalletInventoryItemResponse({

    required  this.giftId,

    required  this.quantity,
  });

  @JsonKey(
    
    name: r'giftId',
    required: true,
    includeIfNull: false,
  )


  final String giftId;



          // minimum: 1
  @JsonKey(
    
    name: r'quantity',
    required: true,
    includeIfNull: false,
  )


  final int quantity;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WalletInventoryItemResponse &&
      other.giftId == giftId &&
      other.quantity == quantity;

    @override
    int get hashCode =>
        giftId.hashCode +
        quantity.hashCode;

  factory WalletInventoryItemResponse.fromJson(Map<String, dynamic> json) => _$WalletInventoryItemResponseFromJson(json);

  Map<String, dynamic> toJson() => _$WalletInventoryItemResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

