// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_url_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UploadUrlResponseCWProxy {
  UploadUrlResponse mediaId(String mediaId);

  UploadUrlResponse status(UploadUrlResponseStatusEnum status);

  UploadUrlResponse uploadUrl(String uploadUrl);

  UploadUrlResponse headers(Map<String, String> headers);

  UploadUrlResponse expiresInSeconds(num expiresInSeconds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UploadUrlResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UploadUrlResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  UploadUrlResponse call({
    String mediaId,
    UploadUrlResponseStatusEnum status,
    String uploadUrl,
    Map<String, String> headers,
    num expiresInSeconds,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUploadUrlResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUploadUrlResponse.copyWith.fieldName(...)`
class _$UploadUrlResponseCWProxyImpl implements _$UploadUrlResponseCWProxy {
  const _$UploadUrlResponseCWProxyImpl(this._value);

  final UploadUrlResponse _value;

  @override
  UploadUrlResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  UploadUrlResponse status(UploadUrlResponseStatusEnum status) =>
      this(status: status);

  @override
  UploadUrlResponse uploadUrl(String uploadUrl) => this(uploadUrl: uploadUrl);

  @override
  UploadUrlResponse headers(Map<String, String> headers) =>
      this(headers: headers);

  @override
  UploadUrlResponse expiresInSeconds(num expiresInSeconds) =>
      this(expiresInSeconds: expiresInSeconds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UploadUrlResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UploadUrlResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  UploadUrlResponse call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? uploadUrl = const $CopyWithPlaceholder(),
    Object? headers = const $CopyWithPlaceholder(),
    Object? expiresInSeconds = const $CopyWithPlaceholder(),
  }) {
    return UploadUrlResponse(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as UploadUrlResponseStatusEnum,
      uploadUrl: uploadUrl == const $CopyWithPlaceholder()
          ? _value.uploadUrl
          // ignore: cast_nullable_to_non_nullable
          : uploadUrl as String,
      headers: headers == const $CopyWithPlaceholder()
          ? _value.headers
          // ignore: cast_nullable_to_non_nullable
          : headers as Map<String, String>,
      expiresInSeconds: expiresInSeconds == const $CopyWithPlaceholder()
          ? _value.expiresInSeconds
          // ignore: cast_nullable_to_non_nullable
          : expiresInSeconds as num,
    );
  }
}

extension $UploadUrlResponseCopyWith on UploadUrlResponse {
  /// Returns a callable class that can be used as follows: `instanceOfUploadUrlResponse.copyWith(...)` or like so:`instanceOfUploadUrlResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UploadUrlResponseCWProxy get copyWith =>
      _$UploadUrlResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UploadUrlResponse _$UploadUrlResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UploadUrlResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'mediaId',
          'status',
          'uploadUrl',
          'headers',
          'expiresInSeconds',
        ],
      );
      final val = UploadUrlResponse(
        mediaId: $checkedConvert('mediaId', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$UploadUrlResponseStatusEnumEnumMap, v),
        ),
        uploadUrl: $checkedConvert('uploadUrl', (v) => v as String),
        headers: $checkedConvert(
          'headers',
          (v) => Map<String, String>.from(v as Map),
        ),
        expiresInSeconds: $checkedConvert('expiresInSeconds', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$UploadUrlResponseToJson(UploadUrlResponse instance) =>
    <String, dynamic>{
      'mediaId': instance.mediaId,
      'status': _$UploadUrlResponseStatusEnumEnumMap[instance.status]!,
      'uploadUrl': instance.uploadUrl,
      'headers': instance.headers,
      'expiresInSeconds': instance.expiresInSeconds,
    };

const _$UploadUrlResponseStatusEnumEnumMap = {
  UploadUrlResponseStatusEnum.uploading: 'uploading',
};
