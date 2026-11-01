//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/wallet_ledger_entry_response.dart';
import 'package:arene_api_client/src/model/wallet_inventory_item_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'wallet_controller_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WalletControllerResponse {
  /// Returns a new [WalletControllerResponse] instance.
  WalletControllerResponse({

    required  this.credits,

    required  this.dailyRechargedFcfa,

    required  this.dailyRechargeLimitFcfa,

    required  this.inventory,

    required  this.transactions,

    required  this.nextCursor,
  });

          // minimum: 0
  @JsonKey(
    
    name: r'credits',
    required: true,
    includeIfNull: false,
  )


  final int credits;



          // minimum: 0
  @JsonKey(
    
    name: r'dailyRechargedFcfa',
    required: true,
    includeIfNull: false,
  )


  final int dailyRechargedFcfa;



          // minimum: 0
  @JsonKey(
    
    name: r'dailyRechargeLimitFcfa',
    required: true,
    includeIfNull: false,
  )


  final int dailyRechargeLimitFcfa;



  @JsonKey(
    
    name: r'inventory',
    required: true,
    includeIfNull: false,
  )


  final List<WalletInventoryItemResponse> inventory;



  @JsonKey(
    
    name: r'transactions',
    required: true,
    includeIfNull: false,
  )


  final List<WalletLedgerEntryResponse> transactions;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WalletControllerResponse &&
      other.credits == credits &&
      other.dailyRechargedFcfa == dailyRechargedFcfa &&
      other.dailyRechargeLimitFcfa == dailyRechargeLimitFcfa &&
      other.inventory == inventory &&
      other.transactions == transactions &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        credits.hashCode +
        dailyRechargedFcfa.hashCode +
        dailyRechargeLimitFcfa.hashCode +
        inventory.hashCode +
        transactions.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory WalletControllerResponse.fromJson(Map<String, dynamic> json) => _$WalletControllerResponseFromJson(json);

  Map<String, dynamic> toJson() => _$WalletControllerResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

