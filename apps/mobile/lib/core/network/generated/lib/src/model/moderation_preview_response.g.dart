// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation_preview_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ModerationPreviewResponseCWProxy {
  ModerationPreviewResponse mediaId(String mediaId);

  ModerationPreviewResponse mediaType(
    ModerationPreviewResponseMediaTypeEnum mediaType,
  );

  ModerationPreviewResponse previewUrl(String previewUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerationPreviewResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerationPreviewResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerationPreviewResponse call({
    String mediaId,
    ModerationPreviewResponseMediaTypeEnum mediaType,
    String previewUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfModerationPreviewResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfModerationPreviewResponse.copyWith.fieldName(...)`
class _$ModerationPreviewResponseCWProxyImpl
    implements _$ModerationPreviewResponseCWProxy {
  const _$ModerationPreviewResponseCWProxyImpl(this._value);

  final ModerationPreviewResponse _value;

  @override
  ModerationPreviewResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  ModerationPreviewResponse mediaType(
    ModerationPreviewResponseMediaTypeEnum mediaType,
  ) => this(mediaType: mediaType);

  @override
  ModerationPreviewResponse previewUrl(String previewUrl) =>
      this(previewUrl: previewUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerationPreviewResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerationPreviewResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerationPreviewResponse call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? previewUrl = const $CopyWithPlaceholder(),
  }) {
    return ModerationPreviewResponse(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as ModerationPreviewResponseMediaTypeEnum,
      previewUrl: previewUrl == const $CopyWithPlaceholder()
          ? _value.previewUrl
          // ignore: cast_nullable_to_non_nullable
          : previewUrl as String,
    );
  }
}

extension $ModerationPreviewResponseCopyWith on ModerationPreviewResponse {
  /// Returns a callable class that can be used as follows: `instanceOfModerationPreviewResponse.copyWith(...)` or like so:`instanceOfModerationPreviewResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ModerationPreviewResponseCWProxy get copyWith =>
      _$ModerationPreviewResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ModerationPreviewResponse _$ModerationPreviewResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ModerationPreviewResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['mediaId', 'mediaType', 'previewUrl']);
  final val = ModerationPreviewResponse(
    mediaId: $checkedConvert('mediaId', (v) => v as String),
    mediaType: $checkedConvert(
      'mediaType',
      (v) => $enumDecode(_$ModerationPreviewResponseMediaTypeEnumEnumMap, v),
    ),
    previewUrl: $checkedConvert('previewUrl', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ModerationPreviewResponseToJson(
  ModerationPreviewResponse instance,
) => <String, dynamic>{
  'mediaId': instance.mediaId,
  'mediaType':
      _$ModerationPreviewResponseMediaTypeEnumEnumMap[instance.mediaType]!,
  'previewUrl': instance.previewUrl,
};

const _$ModerationPreviewResponseMediaTypeEnumEnumMap = {
  ModerationPreviewResponseMediaTypeEnum.image: 'image',
  ModerationPreviewResponseMediaTypeEnum.video: 'video',
};
