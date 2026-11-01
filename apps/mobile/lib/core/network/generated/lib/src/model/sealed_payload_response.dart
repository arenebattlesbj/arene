//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sealed_payload_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SealedPayloadResponse {
  /// Returns a new [SealedPayloadResponse] instance.
  SealedPayloadResponse({

    required  this.nonce,

    required  this.ciphertext,

    required  this.authTag,
  });

  @JsonKey(
    
    name: r'nonce',
    required: true,
    includeIfNull: false,
  )


  final String nonce;



  @JsonKey(
    
    name: r'ciphertext',
    required: true,
    includeIfNull: false,
  )


  final String ciphertext;



  @JsonKey(
    
    name: r'authTag',
    required: true,
    includeIfNull: false,
  )


  final String authTag;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SealedPayloadResponse &&
      other.nonce == nonce &&
      other.ciphertext == ciphertext &&
      other.authTag == authTag;

    @override
    int get hashCode =>
        nonce.hashCode +
        ciphertext.hashCode +
        authTag.hashCode;

  factory SealedPayloadResponse.fromJson(Map<String, dynamic> json) => _$SealedPayloadResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SealedPayloadResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

