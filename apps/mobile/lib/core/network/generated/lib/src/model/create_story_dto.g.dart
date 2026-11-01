// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_story_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateStoryDtoCWProxy {
  CreateStoryDto mediaIds(Set<String> mediaIds);

  CreateStoryDto visibility(CreateStoryDtoVisibilityEnum visibility);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateStoryDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateStoryDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateStoryDto call({
    Set<String> mediaIds,
    CreateStoryDtoVisibilityEnum visibility,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateStoryDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateStoryDto.copyWith.fieldName(...)`
class _$CreateStoryDtoCWProxyImpl implements _$CreateStoryDtoCWProxy {
  const _$CreateStoryDtoCWProxyImpl(this._value);

  final CreateStoryDto _value;

  @override
  CreateStoryDto mediaIds(Set<String> mediaIds) => this(mediaIds: mediaIds);

  @override
  CreateStoryDto visibility(CreateStoryDtoVisibilityEnum visibility) =>
      this(visibility: visibility);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateStoryDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateStoryDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateStoryDto call({
    Object? mediaIds = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
  }) {
    return CreateStoryDto(
      mediaIds: mediaIds == const $CopyWithPlaceholder()
          ? _value.mediaIds
          // ignore: cast_nullable_to_non_nullable
          : mediaIds as Set<String>,
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as CreateStoryDtoVisibilityEnum,
    );
  }
}

extension $CreateStoryDtoCopyWith on CreateStoryDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateStoryDto.copyWith(...)` or like so:`instanceOfCreateStoryDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateStoryDtoCWProxy get copyWith => _$CreateStoryDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateStoryDto _$CreateStoryDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateStoryDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mediaIds', 'visibility']);
      final val = CreateStoryDto(
        mediaIds: $checkedConvert(
          'mediaIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
        ),
        visibility: $checkedConvert(
          'visibility',
          (v) => $enumDecode(_$CreateStoryDtoVisibilityEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateStoryDtoToJson(CreateStoryDto instance) =>
    <String, dynamic>{
      'mediaIds': instance.mediaIds.toList(),
      'visibility': _$CreateStoryDtoVisibilityEnumEnumMap[instance.visibility]!,
    };

const _$CreateStoryDtoVisibilityEnumEnumMap = {
  CreateStoryDtoVisibilityEnum.public: 'public',
  CreateStoryDtoVisibilityEnum.followers: 'followers',
};
