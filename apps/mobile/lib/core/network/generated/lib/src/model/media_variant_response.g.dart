// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_variant_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MediaVariantResponseCWProxy {
  MediaVariantResponse mediaId(String mediaId);

  MediaVariantResponse mediaType(MediaVariantResponseMediaTypeEnum mediaType);

  MediaVariantResponse width(int? width);

  MediaVariantResponse height(int? height);

  MediaVariantResponse durationSeconds(num? durationSeconds);

  MediaVariantResponse variants(Map<String, String> variants);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaVariantResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaVariantResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaVariantResponse call({
    String mediaId,
    MediaVariantResponseMediaTypeEnum mediaType,
    int? width,
    int? height,
    num? durationSeconds,
    Map<String, String> variants,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMediaVariantResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMediaVariantResponse.copyWith.fieldName(...)`
class _$MediaVariantResponseCWProxyImpl
    implements _$MediaVariantResponseCWProxy {
  const _$MediaVariantResponseCWProxyImpl(this._value);

  final MediaVariantResponse _value;

  @override
  MediaVariantResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  MediaVariantResponse mediaType(MediaVariantResponseMediaTypeEnum mediaType) =>
      this(mediaType: mediaType);

  @override
  MediaVariantResponse width(int? width) => this(width: width);

  @override
  MediaVariantResponse height(int? height) => this(height: height);

  @override
  MediaVariantResponse durationSeconds(num? durationSeconds) =>
      this(durationSeconds: durationSeconds);

  @override
  MediaVariantResponse variants(Map<String, String> variants) =>
      this(variants: variants);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaVariantResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaVariantResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaVariantResponse call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? width = const $CopyWithPlaceholder(),
    Object? height = const $CopyWithPlaceholder(),
    Object? durationSeconds = const $CopyWithPlaceholder(),
    Object? variants = const $CopyWithPlaceholder(),
  }) {
    return MediaVariantResponse(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as MediaVariantResponseMediaTypeEnum,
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
      variants: variants == const $CopyWithPlaceholder()
          ? _value.variants
          // ignore: cast_nullable_to_non_nullable
          : variants as Map<String, String>,
    );
  }
}

extension $MediaVariantResponseCopyWith on MediaVariantResponse {
  /// Returns a callable class that can be used as follows: `instanceOfMediaVariantResponse.copyWith(...)` or like so:`instanceOfMediaVariantResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MediaVariantResponseCWProxy get copyWith =>
      _$MediaVariantResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaVariantResponse _$MediaVariantResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MediaVariantResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'mediaId',
      'mediaType',
      'width',
      'height',
      'durationSeconds',
      'variants',
    ],
  );
  final val = MediaVariantResponse(
    mediaId: $checkedConvert('mediaId', (v) => v as String),
    mediaType: $checkedConvert(
      'mediaType',
      (v) => $enumDecode(_$MediaVariantResponseMediaTypeEnumEnumMap, v),
    ),
    width: $checkedConvert('width', (v) => (v as num?)?.toInt()),
    height: $checkedConvert('height', (v) => (v as num?)?.toInt()),
    durationSeconds: $checkedConvert('durationSeconds', (v) => v as num?),
    variants: $checkedConvert(
      'variants',
      (v) => Map<String, String>.from(v as Map),
    ),
  );
  return val;
});

Map<String, dynamic> _$MediaVariantResponseToJson(
  MediaVariantResponse instance,
) => <String, dynamic>{
  'mediaId': instance.mediaId,
  'mediaType': _$MediaVariantResponseMediaTypeEnumEnumMap[instance.mediaType]!,
  'width': instance.width,
  'height': instance.height,
  'durationSeconds': instance.durationSeconds,
  'variants': instance.variants,
};

const _$MediaVariantResponseMediaTypeEnumEnumMap = {
  MediaVariantResponseMediaTypeEnum.image: 'image',
  MediaVariantResponseMediaTypeEnum.video: 'video',
};
