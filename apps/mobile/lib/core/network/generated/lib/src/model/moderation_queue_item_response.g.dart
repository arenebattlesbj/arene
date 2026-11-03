// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation_queue_item_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ModerationQueueItemResponseCWProxy {
  ModerationQueueItemResponse id(String id);

  ModerationQueueItemResponse mediaType(
    ModerationQueueItemResponseMediaTypeEnum mediaType,
  );

  ModerationQueueItemResponse durationSeconds(num? durationSeconds);

  ModerationQueueItemResponse width(int? width);

  ModerationQueueItemResponse height(int? height);

  ModerationQueueItemResponse createdAt(DateTime createdAt);

  ModerationQueueItemResponse authorPseudo(String authorPseudo);

  ModerationQueueItemResponse authorVerified(bool authorVerified);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerationQueueItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerationQueueItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerationQueueItemResponse call({
    String id,
    ModerationQueueItemResponseMediaTypeEnum mediaType,
    num? durationSeconds,
    int? width,
    int? height,
    DateTime createdAt,
    String authorPseudo,
    bool authorVerified,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfModerationQueueItemResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfModerationQueueItemResponse.copyWith.fieldName(...)`
class _$ModerationQueueItemResponseCWProxyImpl
    implements _$ModerationQueueItemResponseCWProxy {
  const _$ModerationQueueItemResponseCWProxyImpl(this._value);

  final ModerationQueueItemResponse _value;

  @override
  ModerationQueueItemResponse id(String id) => this(id: id);

  @override
  ModerationQueueItemResponse mediaType(
    ModerationQueueItemResponseMediaTypeEnum mediaType,
  ) => this(mediaType: mediaType);

  @override
  ModerationQueueItemResponse durationSeconds(num? durationSeconds) =>
      this(durationSeconds: durationSeconds);

  @override
  ModerationQueueItemResponse width(int? width) => this(width: width);

  @override
  ModerationQueueItemResponse height(int? height) => this(height: height);

  @override
  ModerationQueueItemResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  ModerationQueueItemResponse authorPseudo(String authorPseudo) =>
      this(authorPseudo: authorPseudo);

  @override
  ModerationQueueItemResponse authorVerified(bool authorVerified) =>
      this(authorVerified: authorVerified);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerationQueueItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerationQueueItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerationQueueItemResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? durationSeconds = const $CopyWithPlaceholder(),
    Object? width = const $CopyWithPlaceholder(),
    Object? height = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? authorPseudo = const $CopyWithPlaceholder(),
    Object? authorVerified = const $CopyWithPlaceholder(),
  }) {
    return ModerationQueueItemResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as ModerationQueueItemResponseMediaTypeEnum,
      durationSeconds: durationSeconds == const $CopyWithPlaceholder()
          ? _value.durationSeconds
          // ignore: cast_nullable_to_non_nullable
          : durationSeconds as num?,
      width: width == const $CopyWithPlaceholder()
          ? _value.width
          // ignore: cast_nullable_to_non_nullable
          : width as int?,
      height: height == const $CopyWithPlaceholder()
          ? _value.height
          // ignore: cast_nullable_to_non_nullable
          : height as int?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      authorPseudo: authorPseudo == const $CopyWithPlaceholder()
          ? _value.authorPseudo
          // ignore: cast_nullable_to_non_nullable
          : authorPseudo as String,
      authorVerified: authorVerified == const $CopyWithPlaceholder()
          ? _value.authorVerified
          // ignore: cast_nullable_to_non_nullable
          : authorVerified as bool,
    );
  }
}

extension $ModerationQueueItemResponseCopyWith on ModerationQueueItemResponse {
  /// Returns a callable class that can be used as follows: `instanceOfModerationQueueItemResponse.copyWith(...)` or like so:`instanceOfModerationQueueItemResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ModerationQueueItemResponseCWProxy get copyWith =>
      _$ModerationQueueItemResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ModerationQueueItemResponse _$ModerationQueueItemResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ModerationQueueItemResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'mediaType',
      'durationSeconds',
      'width',
      'height',
      'createdAt',
      'authorPseudo',
      'authorVerified',
    ],
  );
  final val = ModerationQueueItemResponse(
    id: $checkedConvert('id', (v) => v as String),
    mediaType: $checkedConvert(
      'mediaType',
      (v) => $enumDecode(_$ModerationQueueItemResponseMediaTypeEnumEnumMap, v),
    ),
    durationSeconds: $checkedConvert('durationSeconds', (v) => v as num?),
    width: $checkedConvert('width', (v) => (v as num?)?.toInt()),
    height: $checkedConvert('height', (v) => (v as num?)?.toInt()),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    authorPseudo: $checkedConvert('authorPseudo', (v) => v as String),
    authorVerified: $checkedConvert('authorVerified', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ModerationQueueItemResponseToJson(
  ModerationQueueItemResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'mediaType':
      _$ModerationQueueItemResponseMediaTypeEnumEnumMap[instance.mediaType]!,
  'durationSeconds': instance.durationSeconds,
  'width': instance.width,
  'height': instance.height,
  'createdAt': instance.createdAt.toIso8601String(),
  'authorPseudo': instance.authorPseudo,
  'authorVerified': instance.authorVerified,
};

const _$ModerationQueueItemResponseMediaTypeEnumEnumMap = {
  ModerationQueueItemResponseMediaTypeEnum.image: 'image',
  ModerationQueueItemResponseMediaTypeEnum.video: 'video',
};
