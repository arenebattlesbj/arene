// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'creator_verification_request_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatorVerificationRequestResponseCWProxy {
  CreatorVerificationRequestResponse id(String id);

  CreatorVerificationRequestResponse status(String status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorVerificationRequestResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorVerificationRequestResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorVerificationRequestResponse call({String id, String status});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatorVerificationRequestResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatorVerificationRequestResponse.copyWith.fieldName(...)`
class _$CreatorVerificationRequestResponseCWProxyImpl
    implements _$CreatorVerificationRequestResponseCWProxy {
  const _$CreatorVerificationRequestResponseCWProxyImpl(this._value);

  final CreatorVerificationRequestResponse _value;

  @override
  CreatorVerificationRequestResponse id(String id) => this(id: id);

  @override
  CreatorVerificationRequestResponse status(String status) =>
      this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorVerificationRequestResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorVerificationRequestResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorVerificationRequestResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return CreatorVerificationRequestResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as String,
    );
  }
}

extension $CreatorVerificationRequestResponseCopyWith
    on CreatorVerificationRequestResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCreatorVerificationRequestResponse.copyWith(...)` or like so:`instanceOfCreatorVerificationRequestResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatorVerificationRequestResponseCWProxy get copyWith =>
      _$CreatorVerificationRequestResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatorVerificationRequestResponse _$CreatorVerificationRequestResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreatorVerificationRequestResponse', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['id', 'status']);
  final val = CreatorVerificationRequestResponse(
    id: $checkedConvert('id', (v) => v as String),
    status: $checkedConvert('status', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreatorVerificationRequestResponseToJson(
  CreatorVerificationRequestResponse instance,
) => <String, dynamic>{'id': instance.id, 'status': instance.status};
