//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'google_play_recharge_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GooglePlayRechargeDto {
  /// Returns a new [GooglePlayRechargeDto] instance.
  GooglePlayRechargeDto({

    required  this.packId,

    required  this.idempotencyKey,

    required  this.purchaseToken,
  });

  @JsonKey(
    
    name: r'packId',
    required: true,
    includeIfNull: false,
  )


  final String packId;



  @JsonKey(
    
    name: r'idempotencyKey',
    required: true,
    includeIfNull: false,
  )


  final String idempotencyKey;



  @JsonKey(
    
    name: r'purchaseToken',
    required: true,
    includeIfNull: false,
  )


  final String purchaseToken;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GooglePlayRechargeDto &&
      other.packId == packId &&
      other.idempotencyKey == idempotencyKey &&
      other.purchaseToken == purchaseToken;

    @override
    int get hashCode =>
        packId.hashCode +
        idempotencyKey.hashCode +
        purchaseToken.hashCode;

  factory GooglePlayRechargeDto.fromJson(Map<String, dynamic> json) => _$GooglePlayRechargeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GooglePlayRechargeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

