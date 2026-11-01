//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/gift_send_ledger_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gift_send_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftSendResponse {
  /// Returns a new [GiftSendResponse] instance.
  GiftSendResponse({

    required  this.transaction,

    required  this.replay,

    required  this.energyGain,

    required  this.eventSeq,
  });

  @JsonKey(
    
    name: r'transaction',
    required: true,
    includeIfNull: false,
  )


  final GiftSendLedgerResponse transaction;



  @JsonKey(
    
    name: r'replay',
    required: true,
    includeIfNull: false,
  )


  final bool replay;



          // minimum: 1
  @JsonKey(
    
    name: r'energyGain',
    required: true,
    includeIfNull: false,
  )


  final num energyGain;



          // minimum: 1
  @JsonKey(
    
    name: r'eventSeq',
    required: true,
    includeIfNull: false,
  )


  final num eventSeq;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftSendResponse &&
      other.transaction == transaction &&
      other.replay == replay &&
      other.energyGain == energyGain &&
      other.eventSeq == eventSeq;

    @override
    int get hashCode =>
        transaction.hashCode +
        replay.hashCode +
        energyGain.hashCode +
        eventSeq.hashCode;

  factory GiftSendResponse.fromJson(Map<String, dynamic> json) => _$GiftSendResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GiftSendResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

