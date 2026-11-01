//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'gift_send_ledger_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftSendLedgerResponse {
  /// Returns a new [GiftSendLedgerResponse] instance.
  GiftSendLedgerResponse({

    required  this.id,

    required  this.receiptNumber,

    required  this.operation,

    required  this.creditDelta,

    required  this.amountFcfa,

    required  this.description,

    required  this.giftId,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'receiptNumber',
    required: true,
    includeIfNull: false,
  )


  final String receiptNumber;



  @JsonKey(
    
    name: r'operation',
    required: true,
    includeIfNull: false,
  )


  final GiftSendLedgerResponseOperationEnum operation;



  @JsonKey(
    
    name: r'creditDelta',
    required: true,
    includeIfNull: false,
  )


  final num creditDelta;



  @JsonKey(
    
    name: r'amountFcfa',
    required: true,
    includeIfNull: false,
  )


  final num amountFcfa;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;



  @JsonKey(
    
    name: r'giftId',
    required: true,
    includeIfNull: true,
  )


  final Object? giftId;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftSendLedgerResponse &&
      other.id == id &&
      other.receiptNumber == receiptNumber &&
      other.operation == operation &&
      other.creditDelta == creditDelta &&
      other.amountFcfa == amountFcfa &&
      other.description == description &&
      other.giftId == giftId &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        receiptNumber.hashCode +
        operation.hashCode +
        creditDelta.hashCode +
        amountFcfa.hashCode +
        description.hashCode +
        (giftId == null ? 0 : giftId.hashCode) +
        createdAt.hashCode;

  factory GiftSendLedgerResponse.fromJson(Map<String, dynamic> json) => _$GiftSendLedgerResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GiftSendLedgerResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum GiftSendLedgerResponseOperationEnum {
@JsonValue(r'gift_send')
giftSend(r'gift_send');

const GiftSendLedgerResponseOperationEnum(this.value);

final String value;

@override
String toString() => value;
}


