// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_post_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatePostDtoCWProxy {
  CreatePostDto body(Object? body);

  CreatePostDto mediaIds(Set<String> mediaIds);

  CreatePostDto visibility(CreatePostDtoVisibilityEnum visibility);

  CreatePostDto kind(CreatePostDtoKindEnum? kind);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatePostDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatePostDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatePostDto call({
    Object? body,
    Set<String> mediaIds,
    CreatePostDtoVisibilityEnum visibility,
    CreatePostDtoKindEnum? kind,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatePostDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatePostDto.copyWith.fieldName(...)`
class _$CreatePostDtoCWProxyImpl implements _$CreatePostDtoCWProxy {
  const _$CreatePostDtoCWProxyImpl(this._value);

  final CreatePostDto _value;

  @override
  CreatePostDto body(Object? body) => this(body: body);

  @override
  CreatePostDto mediaIds(Set<String> mediaIds) => this(mediaIds: mediaIds);

  @override
  CreatePostDto visibility(CreatePostDtoVisibilityEnum visibility) =>
      this(visibility: visibility);

  @override
  CreatePostDto kind(CreatePostDtoKindEnum? kind) => this(kind: kind);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatePostDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatePostDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatePostDto call({
    Object? body = const $CopyWithPlaceholder(),
    Object? mediaIds = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
  }) {
    return CreatePostDto(
      body: body == const $CopyWithPlaceholder()
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as Object?,
      mediaIds: mediaIds == const $CopyWithPlaceholder()
          ? _value.mediaIds
          // ignore: cast_nullable_to_non_nullable
          : mediaIds as Set<String>,
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as CreatePostDtoVisibilityEnum,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CreatePostDtoKindEnum?,
    );
  }
}

extension $CreatePostDtoCopyWith on CreatePostDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreatePostDto.copyWith(...)` or like so:`instanceOfCreatePostDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatePostDtoCWProxy get copyWith => _$CreatePostDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatePostDto _$CreatePostDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreatePostDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mediaIds', 'visibility']);
      final val = CreatePostDto(
        body: $checkedConvert('body', (v) => v),
        mediaIds: $checkedConvert(
          'mediaIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
        ),
        visibility: $checkedConvert(
          'visibility',
          (v) => $enumDecode(_$CreatePostDtoVisibilityEnumEnumMap, v),
        ),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecodeNullable(_$CreatePostDtoKindEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreatePostDtoToJson(CreatePostDto instance) =>
    <String, dynamic>{
      'body': ?instance.body,
      'mediaIds': instance.mediaIds.toList(),
      'visibility': _$CreatePostDtoVisibilityEnumEnumMap[instance.visibility]!,
      'kind': ?_$CreatePostDtoKindEnumEnumMap[instance.kind],
    };

const _$CreatePostDtoVisibilityEnumEnumMap = {
  CreatePostDtoVisibilityEnum.public: 'public',
  CreatePostDtoVisibilityEnum.followers: 'followers',
};

const _$CreatePostDtoKindEnumEnumMap = {
  CreatePostDtoKindEnum.normal: 'normal',
  CreatePostDtoKindEnum.avatarUpdate: 'avatar_update',
  CreatePostDtoKindEnum.coverUpdate: 'cover_update',
};
