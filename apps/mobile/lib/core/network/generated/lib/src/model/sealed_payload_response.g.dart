// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sealed_payload_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SealedPayloadResponseCWProxy {
  SealedPayloadResponse nonce(String nonce);

  SealedPayloadResponse ciphertext(String ciphertext);

  SealedPayloadResponse authTag(String authTag);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SealedPayloadResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SealedPayloadResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SealedPayloadResponse call({String nonce, String ciphertext, String authTag});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSealedPayloadResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSealedPayloadResponse.copyWith.fieldName(...)`
class _$SealedPayloadResponseCWProxyImpl
    implements _$SealedPayloadResponseCWProxy {
  const _$SealedPayloadResponseCWProxyImpl(this._value);

  final SealedPayloadResponse _value;

  @override
  SealedPayloadResponse nonce(String nonce) => this(nonce: nonce);

  @override
  SealedPayloadResponse ciphertext(String ciphertext) =>
      this(ciphertext: ciphertext);

  @override
  SealedPayloadResponse authTag(String authTag) => this(authTag: authTag);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SealedPayloadResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SealedPayloadResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SealedPayloadResponse call({
    Object? nonce = const $CopyWithPlaceholder(),
    Object? ciphertext = const $CopyWithPlaceholder(),
    Object? authTag = const $CopyWithPlaceholder(),
  }) {
    return SealedPayloadResponse(
      nonce: nonce == const $CopyWithPlaceholder()
          ? _value.nonce
          // ignore: cast_nullable_to_non_nullable
          : nonce as String,
      ciphertext: ciphertext == const $CopyWithPlaceholder()
          ? _value.ciphertext
          // ignore: cast_nullable_to_non_nullable
          : ciphertext as String,
      authTag: authTag == const $CopyWithPlaceholder()
          ? _value.authTag
          // ignore: cast_nullable_to_non_nullable
          : authTag as String,
    );
  }
}

extension $SealedPayloadResponseCopyWith on SealedPayloadResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSealedPayloadResponse.copyWith(...)` or like so:`instanceOfSealedPayloadResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SealedPayloadResponseCWProxy get copyWith =>
      _$SealedPayloadResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SealedPayloadResponse _$SealedPayloadResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SealedPayloadResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['nonce', 'ciphertext', 'authTag']);
  final val = SealedPayloadResponse(
    nonce: $checkedConvert('nonce', (v) => v as String),
    ciphertext: $checkedConvert('ciphertext', (v) => v as String),
    authTag: $checkedConvert('authTag', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$SealedPayloadResponseToJson(
  SealedPayloadResponse instance,
) => <String, dynamic>{
  'nonce': instance.nonce,
  'ciphertext': instance.ciphertext,
  'authTag': instance.authTag,
};
