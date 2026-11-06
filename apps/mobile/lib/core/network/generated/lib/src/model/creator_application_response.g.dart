// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'creator_application_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatorApplicationResponseCWProxy {
  CreatorApplicationResponse id(String id);

  CreatorApplicationResponse creatorName(String creatorName);

  CreatorApplicationResponse category(String category);

  CreatorApplicationResponse mediaId(String mediaId);

  CreatorApplicationResponse status(
    CreatorApplicationResponseStatusEnum status,
  );

  CreatorApplicationResponse reason(String? reason);

  CreatorApplicationResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorApplicationResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorApplicationResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorApplicationResponse call({
    String id,
    String creatorName,
    String category,
    String mediaId,
    CreatorApplicationResponseStatusEnum status,
    String? reason,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatorApplicationResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatorApplicationResponse.copyWith.fieldName(...)`
class _$CreatorApplicationResponseCWProxyImpl
    implements _$CreatorApplicationResponseCWProxy {
  const _$CreatorApplicationResponseCWProxyImpl(this._value);

  final CreatorApplicationResponse _value;

  @override
  CreatorApplicationResponse id(String id) => this(id: id);

  @override
  CreatorApplicationResponse creatorName(String creatorName) =>
      this(creatorName: creatorName);

  @override
  CreatorApplicationResponse category(String category) =>
      this(category: category);

  @override
  CreatorApplicationResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  CreatorApplicationResponse status(
    CreatorApplicationResponseStatusEnum status,
  ) => this(status: status);

  @override
  CreatorApplicationResponse reason(String? reason) => this(reason: reason);

  @override
  CreatorApplicationResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorApplicationResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorApplicationResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorApplicationResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? creatorName = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return CreatorApplicationResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      creatorName: creatorName == const $CopyWithPlaceholder()
          ? _value.creatorName
          // ignore: cast_nullable_to_non_nullable
          : creatorName as String,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as String,
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CreatorApplicationResponseStatusEnum,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $CreatorApplicationResponseCopyWith on CreatorApplicationResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCreatorApplicationResponse.copyWith(...)` or like so:`instanceOfCreatorApplicationResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatorApplicationResponseCWProxy get copyWith =>
      _$CreatorApplicationResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatorApplicationResponse _$CreatorApplicationResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreatorApplicationResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'creatorName',
      'category',
      'mediaId',
      'status',
      'reason',
      'createdAt',
    ],
  );
  final val = CreatorApplicationResponse(
    id: $checkedConvert('id', (v) => v as String),
    creatorName: $checkedConvert('creatorName', (v) => v as String),
    category: $checkedConvert('category', (v) => v as String),
    mediaId: $checkedConvert('mediaId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CreatorApplicationResponseStatusEnumEnumMap, v),
    ),
    reason: $checkedConvert('reason', (v) => v as String?),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CreatorApplicationResponseToJson(
  CreatorApplicationResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'creatorName': instance.creatorName,
  'category': instance.category,
  'mediaId': instance.mediaId,
  'status': _$CreatorApplicationResponseStatusEnumEnumMap[instance.status]!,
  'reason': instance.reason,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$CreatorApplicationResponseStatusEnumEnumMap = {
  CreatorApplicationResponseStatusEnum.pending: 'pending',
  CreatorApplicationResponseStatusEnum.accepted: 'accepted',
  CreatorApplicationResponseStatusEnum.rejected: 'rejected',
};
