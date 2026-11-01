// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_status_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MediaStatusResponseCWProxy {
  MediaStatusResponse mediaId(String mediaId);

  MediaStatusResponse status(MediaStatusResponseStatusEnum status);

  MediaStatusResponse mediaType(MediaStatusResponseMediaTypeEnum mediaType);

  MediaStatusResponse width(int? width);

  MediaStatusResponse height(int? height);

  MediaStatusResponse durationSeconds(num? durationSeconds);

  MediaStatusResponse rejectionReason(String? rejectionReason);

  MediaStatusResponse variants(Map<String, String>? variants);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaStatusResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaStatusResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaStatusResponse call({
    String mediaId,
    MediaStatusResponseStatusEnum status,
    MediaStatusResponseMediaTypeEnum mediaType,
    int? width,
    int? height,
    num? durationSeconds,
    String? rejectionReason,
    Map<String, String>? variants,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMediaStatusResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMediaStatusResponse.copyWith.fieldName(...)`
class _$MediaStatusResponseCWProxyImpl implements _$MediaStatusResponseCWProxy {
  const _$MediaStatusResponseCWProxyImpl(this._value);

  final MediaStatusResponse _value;

  @override
  MediaStatusResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  MediaStatusResponse status(MediaStatusResponseStatusEnum status) =>
      this(status: status);

  @override
  MediaStatusResponse mediaType(MediaStatusResponseMediaTypeEnum mediaType) =>
      this(mediaType: mediaType);

  @override
  MediaStatusResponse width(int? width) => this(width: width);

  @override
  MediaStatusResponse height(int? height) => this(height: height);

  @override
  MediaStatusResponse durationSeconds(num? durationSeconds) =>
      this(durationSeconds: durationSeconds);

  @override
  MediaStatusResponse rejectionReason(String? rejectionReason) =>
      this(rejectionReason: rejectionReason);

  @override
  MediaStatusResponse variants(Map<String, String>? variants) =>
      this(variants: variants);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaStatusResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaStatusResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaStatusResponse call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? width = const $CopyWithPlaceholder(),
    Object? height = const $CopyWithPlaceholder(),
    Object? durationSeconds = const $CopyWithPlaceholder(),
    Object? rejectionReason = const $CopyWithPlaceholder(),
    Object? variants = const $CopyWithPlaceholder(),
  }) {
    return MediaStatusResponse(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as MediaStatusResponseStatusEnum,
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as MediaStatusResponseMediaTypeEnum,
      width: width == const $CopyWithPlaceholder()
          ? _value.width
          // ignore: cast_nullable_to_non_nullable
          : width as int?,
      height: height == const $CopyWithPlaceholder()
          ? _value.height
          // ignore: cast_nullable_to_non_nullable
          : height as int?,
      durationSeconds: durationSeconds == const $CopyWithPlaceholder()
          ? _value.durationSeconds
          // ignore: cast_nullable_to_non_nullable
          : durationSeconds as num?,
      rejectionReason: rejectionReason == const $CopyWithPlaceholder()
          ? _value.rejectionReason
          // ignore: cast_nullable_to_non_nullable
          : rejectionReason as String?,
      variants: variants == const $CopyWithPlaceholder()
          ? _value.variants
          // ignore: cast_nullable_to_non_nullable
          : variants as Map<String, String>?,
    );
  }
}

extension $MediaStatusResponseCopyWith on MediaStatusResponse {
  /// Returns a callable class that can be used as follows: `instanceOfMediaStatusResponse.copyWith(...)` or like so:`instanceOfMediaStatusResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MediaStatusResponseCWProxy get copyWith =>
      _$MediaStatusResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaStatusResponse _$MediaStatusResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MediaStatusResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'mediaId',
      'status',
      'mediaType',
      'width',
      'height',
      'durationSeconds',
      'rejectionReason',
    ],
  );
  final val = MediaStatusResponse(
    mediaId: $checkedConvert('mediaId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$MediaStatusResponseStatusEnumEnumMap, v),
    ),
    mediaType: $checkedConvert(
      'mediaType',
      (v) => $enumDecode(_$MediaStatusResponseMediaTypeEnumEnumMap, v),
    ),
    width: $checkedConvert('width', (v) => (v as num?)?.toInt()),
    height: $checkedConvert('height', (v) => (v as num?)?.toInt()),
    durationSeconds: $checkedConvert('durationSeconds', (v) => v as num?),
    rejectionReason: $checkedConvert('rejectionReason', (v) => v as String?),
    variants: $checkedConvert(
      'variants',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as String)),
    ),
  );
  return val;
});

Map<String, dynamic> _$MediaStatusResponseToJson(
  MediaStatusResponse instance,
) => <String, dynamic>{
  'mediaId': instance.mediaId,
  'status': _$MediaStatusResponseStatusEnumEnumMap[instance.status]!,
  'mediaType': _$MediaStatusResponseMediaTypeEnumEnumMap[instance.mediaType]!,
  'width': instance.width,
  'height': instance.height,
  'durationSeconds': instance.durationSeconds,
  'rejectionReason': instance.rejectionReason,
  'variants': ?instance.variants,
};

const _$MediaStatusResponseStatusEnumEnumMap = {
  MediaStatusResponseStatusEnum.uploading: 'uploading',
  MediaStatusResponseStatusEnum.queued: 'queued',
  MediaStatusResponseStatusEnum.processing: 'processing',
  MediaStatusResponseStatusEnum.pendingModeration: 'pending_moderation',
  MediaStatusResponseStatusEnum.ready: 'ready',
  MediaStatusResponseStatusEnum.rejected: 'rejected',
  MediaStatusResponseStatusEnum.failed: 'failed',
  MediaStatusResponseStatusEnum.expired: 'expired',
};

const _$MediaStatusResponseMediaTypeEnumEnumMap = {
  MediaStatusResponseMediaTypeEnum.image: 'image',
  MediaStatusResponseMediaTypeEnum.video: 'video',
};
