// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complete_upload_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CompleteUploadResponseCWProxy {
  CompleteUploadResponse mediaId(String mediaId);

  CompleteUploadResponse status(CompleteUploadResponseStatusEnum status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CompleteUploadResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CompleteUploadResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CompleteUploadResponse call({
    String mediaId,
    CompleteUploadResponseStatusEnum status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCompleteUploadResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCompleteUploadResponse.copyWith.fieldName(...)`
class _$CompleteUploadResponseCWProxyImpl
    implements _$CompleteUploadResponseCWProxy {
  const _$CompleteUploadResponseCWProxyImpl(this._value);

  final CompleteUploadResponse _value;

  @override
  CompleteUploadResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  CompleteUploadResponse status(CompleteUploadResponseStatusEnum status) =>
      this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CompleteUploadResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CompleteUploadResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CompleteUploadResponse call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return CompleteUploadResponse(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CompleteUploadResponseStatusEnum,
    );
  }
}

extension $CompleteUploadResponseCopyWith on CompleteUploadResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCompleteUploadResponse.copyWith(...)` or like so:`instanceOfCompleteUploadResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CompleteUploadResponseCWProxy get copyWith =>
      _$CompleteUploadResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompleteUploadResponse _$CompleteUploadResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CompleteUploadResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['mediaId', 'status']);
  final val = CompleteUploadResponse(
    mediaId: $checkedConvert('mediaId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CompleteUploadResponseStatusEnumEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$CompleteUploadResponseToJson(
  CompleteUploadResponse instance,
) => <String, dynamic>{
  'mediaId': instance.mediaId,
  'status': _$CompleteUploadResponseStatusEnumEnumMap[instance.status]!,
};

const _$CompleteUploadResponseStatusEnumEnumMap = {
  CompleteUploadResponseStatusEnum.queued: 'queued',
  CompleteUploadResponseStatusEnum.processing: 'processing',
  CompleteUploadResponseStatusEnum.pendingModeration: 'pending_moderation',
  CompleteUploadResponseStatusEnum.ready: 'ready',
  CompleteUploadResponseStatusEnum.rejected: 'rejected',
  CompleteUploadResponseStatusEnum.failed: 'failed',
  CompleteUploadResponseStatusEnum.expired: 'expired',
};
