//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/wallet_ledger_entry_response.dart';
import 'package:arene_api_client/src/model/wallet_inventory_item_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gift_purchase_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftPurchaseResponse {
  /// Returns a new [GiftPurchaseResponse] instance.
  GiftPurchaseResponse({

    required  this.transaction,

    required  this.credits,

    required  this.inventory,
  });

  @JsonKey(
    
    name: r'transaction',
    required: true,
    includeIfNull: false,
  )


  final WalletLedgerEntryResponse transaction;



          // minimum: 0
  @JsonKey(
    
    name: r'credits',
    required: true,
    includeIfNull: false,
  )


  final int credits;



  @JsonKey(
    
    name: r'inventory',
    required: true,
    includeIfNull: false,
  )


  final List<WalletInventoryItemResponse> inventory;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftPurchaseResponse &&
      other.transaction == transaction &&
      other.credits == credits &&
      other.inventory == inventory;

    @override
    int get hashCode =>
        transaction.hashCode +
        credits.hashCode +
        inventory.hashCode;

  factory GiftPurchaseResponse.fromJson(Map<String, dynamic> json) => _$GiftPurchaseResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GiftPurchaseResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

