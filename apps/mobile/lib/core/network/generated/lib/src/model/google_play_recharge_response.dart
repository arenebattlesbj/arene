//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/wallet_ledger_entry_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'google_play_recharge_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GooglePlayRechargeResponse {
  /// Returns a new [GooglePlayRechargeResponse] instance.
  GooglePlayRechargeResponse({

    required  this.transaction,

    required  this.replay,
  });

  @JsonKey(
    
    name: r'transaction',
    required: true,
    includeIfNull: false,
  )


  final WalletLedgerEntryResponse transaction;



  @JsonKey(
    
    name: r'replay',
    required: true,
    includeIfNull: false,
  )


  final bool replay;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GooglePlayRechargeResponse &&
      other.transaction == transaction &&
      other.replay == replay;

    @override
    int get hashCode =>
        transaction.hashCode +
        replay.hashCode;

  factory GooglePlayRechargeResponse.fromJson(Map<String, dynamic> json) => _$GooglePlayRechargeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GooglePlayRechargeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

