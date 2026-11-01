// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'creator_verification_state_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatorVerificationStateResponseCWProxy {
  CreatorVerificationStateResponse status(
    CreatorVerificationStateResponseStatusEnum status,
  );

  CreatorVerificationStateResponse refusalReason(String? refusalReason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorVerificationStateResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorVerificationStateResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorVerificationStateResponse call({
    CreatorVerificationStateResponseStatusEnum status,
    String? refusalReason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatorVerificationStateResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatorVerificationStateResponse.copyWith.fieldName(...)`
class _$CreatorVerificationStateResponseCWProxyImpl
    implements _$CreatorVerificationStateResponseCWProxy {
  const _$CreatorVerificationStateResponseCWProxyImpl(this._value);

  final CreatorVerificationStateResponse _value;

  @override
  CreatorVerificationStateResponse status(
    CreatorVerificationStateResponseStatusEnum status,
  ) => this(status: status);

  @override
  CreatorVerificationStateResponse refusalReason(String? refusalReason) =>
      this(refusalReason: refusalReason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorVerificationStateResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorVerificationStateResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorVerificationStateResponse call({
    Object? status = const $CopyWithPlaceholder(),
    Object? refusalReason = const $CopyWithPlaceholder(),
  }) {
    return CreatorVerificationStateResponse(
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CreatorVerificationStateResponseStatusEnum,
      refusalReason: refusalReason == const $CopyWithPlaceholder()
          ? _value.refusalReason
          // ignore: cast_nullable_to_non_nullable
          : refusalReason as String?,
    );
  }
}

extension $CreatorVerificationStateResponseCopyWith
    on CreatorVerificationStateResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCreatorVerificationStateResponse.copyWith(...)` or like so:`instanceOfCreatorVerificationStateResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatorVerificationStateResponseCWProxy get copyWith =>
      _$CreatorVerificationStateResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatorVerificationStateResponse _$CreatorVerificationStateResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreatorVerificationStateResponse', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['status', 'refusalReason']);
  final val = CreatorVerificationStateResponse(
    status: $checkedConvert(
      'status',
      (v) =>
          $enumDecode(_$CreatorVerificationStateResponseStatusEnumEnumMap, v),
    ),
    refusalReason: $checkedConvert('refusalReason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CreatorVerificationStateResponseToJson(
  CreatorVerificationStateResponse instance,
) => <String, dynamic>{
  'status':
      _$CreatorVerificationStateResponseStatusEnumEnumMap[instance.status]!,
  'refusalReason': instance.refusalReason,
};

const _$CreatorVerificationStateResponseStatusEnumEnumMap = {
  CreatorVerificationStateResponseStatusEnum.pending: 'pending',
  CreatorVerificationStateResponseStatusEnum.verified: 'verified',
  CreatorVerificationStateResponseStatusEnum.refused: 'refused',
  CreatorVerificationStateResponseStatusEnum.none: 'none',
};
