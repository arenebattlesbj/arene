// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_media_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateMediaDtoCWProxy {
  CreateMediaDto mediaType(CreateMediaDtoMediaTypeEnum mediaType);

  CreateMediaDto contentType(CreateMediaDtoContentTypeEnum contentType);

  CreateMediaDto sizeBytes(num sizeBytes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateMediaDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateMediaDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateMediaDto call({
    CreateMediaDtoMediaTypeEnum mediaType,
    CreateMediaDtoContentTypeEnum contentType,
    num sizeBytes,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateMediaDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateMediaDto.copyWith.fieldName(...)`
class _$CreateMediaDtoCWProxyImpl implements _$CreateMediaDtoCWProxy {
  const _$CreateMediaDtoCWProxyImpl(this._value);

  final CreateMediaDto _value;

  @override
  CreateMediaDto mediaType(CreateMediaDtoMediaTypeEnum mediaType) =>
      this(mediaType: mediaType);

  @override
  CreateMediaDto contentType(CreateMediaDtoContentTypeEnum contentType) =>
      this(contentType: contentType);

  @override
  CreateMediaDto sizeBytes(num sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateMediaDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateMediaDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateMediaDto call({
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? contentType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
  }) {
    return CreateMediaDto(
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as CreateMediaDtoMediaTypeEnum,
      contentType: contentType == const $CopyWithPlaceholder()
          ? _value.contentType
          // ignore: cast_nullable_to_non_nullable
          : contentType as CreateMediaDtoContentTypeEnum,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as num,
    );
  }
}

extension $CreateMediaDtoCopyWith on CreateMediaDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateMediaDto.copyWith(...)` or like so:`instanceOfCreateMediaDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateMediaDtoCWProxy get copyWith => _$CreateMediaDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateMediaDto _$CreateMediaDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateMediaDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['mediaType', 'contentType', 'sizeBytes'],
      );
      final val = CreateMediaDto(
        mediaType: $checkedConvert(
          'mediaType',
          (v) => $enumDecode(_$CreateMediaDtoMediaTypeEnumEnumMap, v),
        ),
        contentType: $checkedConvert(
          'contentType',
          (v) => $enumDecode(_$CreateMediaDtoContentTypeEnumEnumMap, v),
        ),
        sizeBytes: $checkedConvert('sizeBytes', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$CreateMediaDtoToJson(
  CreateMediaDto instance,
) => <String, dynamic>{
  'mediaType': _$CreateMediaDtoMediaTypeEnumEnumMap[instance.mediaType]!,
  'contentType': _$CreateMediaDtoContentTypeEnumEnumMap[instance.contentType]!,
  'sizeBytes': instance.sizeBytes,
};

const _$CreateMediaDtoMediaTypeEnumEnumMap = {
  CreateMediaDtoMediaTypeEnum.image: 'image',
  CreateMediaDtoMediaTypeEnum.video: 'video',
};

const _$CreateMediaDtoContentTypeEnumEnumMap = {
  CreateMediaDtoContentTypeEnum.imageSlashJpeg: 'image/jpeg',
  CreateMediaDtoContentTypeEnum.imageSlashPng: 'image/png',
  CreateMediaDtoContentTypeEnum.imageSlashWebp: 'image/webp',
  CreateMediaDtoContentTypeEnum.videoSlashMp4: 'video/mp4',
  CreateMediaDtoContentTypeEnum.videoSlashQuicktime: 'video/quicktime',
};
