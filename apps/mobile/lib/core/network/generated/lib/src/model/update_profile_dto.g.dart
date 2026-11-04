// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_profile_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateProfileDtoCWProxy {
  UpdateProfileDto category(Object? category);

  UpdateProfileDto presentation(Object? presentation);

  UpdateProfileDto campName(Object? campName);

  UpdateProfileDto campColorId(UpdateProfileDtoCampColorIdEnum? campColorId);

  UpdateProfileDto avatarMediaId(Object? avatarMediaId);

  UpdateProfileDto coverMediaId(Object? coverMediaId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateProfileDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateProfileDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateProfileDto call({
    Object? category,
    Object? presentation,
    Object? campName,
    UpdateProfileDtoCampColorIdEnum? campColorId,
    Object? avatarMediaId,
    Object? coverMediaId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateProfileDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateProfileDto.copyWith.fieldName(...)`
class _$UpdateProfileDtoCWProxyImpl implements _$UpdateProfileDtoCWProxy {
  const _$UpdateProfileDtoCWProxyImpl(this._value);

  final UpdateProfileDto _value;

  @override
  UpdateProfileDto category(Object? category) => this(category: category);

  @override
  UpdateProfileDto presentation(Object? presentation) =>
      this(presentation: presentation);

  @override
  UpdateProfileDto campName(Object? campName) => this(campName: campName);

  @override
  UpdateProfileDto campColorId(UpdateProfileDtoCampColorIdEnum? campColorId) =>
      this(campColorId: campColorId);

  @override
  UpdateProfileDto avatarMediaId(Object? avatarMediaId) =>
      this(avatarMediaId: avatarMediaId);

  @override
  UpdateProfileDto coverMediaId(Object? coverMediaId) =>
      this(coverMediaId: coverMediaId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateProfileDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateProfileDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateProfileDto call({
    Object? category = const $CopyWithPlaceholder(),
    Object? presentation = const $CopyWithPlaceholder(),
    Object? campName = const $CopyWithPlaceholder(),
    Object? campColorId = const $CopyWithPlaceholder(),
    Object? avatarMediaId = const $CopyWithPlaceholder(),
    Object? coverMediaId = const $CopyWithPlaceholder(),
  }) {
    return UpdateProfileDto(
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as Object?,
      presentation: presentation == const $CopyWithPlaceholder()
          ? _value.presentation
          // ignore: cast_nullable_to_non_nullable
          : presentation as Object?,
      campName: campName == const $CopyWithPlaceholder()
          ? _value.campName
          // ignore: cast_nullable_to_non_nullable
          : campName as Object?,
      campColorId: campColorId == const $CopyWithPlaceholder()
          ? _value.campColorId
          // ignore: cast_nullable_to_non_nullable
          : campColorId as UpdateProfileDtoCampColorIdEnum?,
      avatarMediaId: avatarMediaId == const $CopyWithPlaceholder()
          ? _value.avatarMediaId
          // ignore: cast_nullable_to_non_nullable
          : avatarMediaId as Object?,
      coverMediaId: coverMediaId == const $CopyWithPlaceholder()
          ? _value.coverMediaId
          // ignore: cast_nullable_to_non_nullable
          : coverMediaId as Object?,
    );
  }
}

extension $UpdateProfileDtoCopyWith on UpdateProfileDto {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateProfileDto.copyWith(...)` or like so:`instanceOfUpdateProfileDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateProfileDtoCWProxy get copyWith => _$UpdateProfileDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProfileDto _$UpdateProfileDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateProfileDto', json, ($checkedConvert) {
      final val = UpdateProfileDto(
        category: $checkedConvert('category', (v) => v),
        presentation: $checkedConvert('presentation', (v) => v),
        campName: $checkedConvert('campName', (v) => v),
        campColorId: $checkedConvert(
          'campColorId',
          (v) =>
              $enumDecodeNullable(_$UpdateProfileDtoCampColorIdEnumEnumMap, v),
        ),
        avatarMediaId: $checkedConvert('avatarMediaId', (v) => v),
        coverMediaId: $checkedConvert('coverMediaId', (v) => v),
      );
      return val;
    });

Map<String, dynamic> _$UpdateProfileDtoToJson(UpdateProfileDto instance) =>
    <String, dynamic>{
      'category': ?instance.category,
      'presentation': ?instance.presentation,
      'campName': ?instance.campName,
      'campColorId':
          ?_$UpdateProfileDtoCampColorIdEnumEnumMap[instance.campColorId],
      'avatarMediaId': ?instance.avatarMediaId,
      'coverMediaId': ?instance.coverMediaId,
    };

const _$UpdateProfileDtoCampColorIdEnumEnumMap = {
  UpdateProfileDtoCampColorIdEnum.lagoon: 'lagoon',
  UpdateProfileDtoCampColorIdEnum.electricBlue: 'electric_blue',
  UpdateProfileDtoCampColorIdEnum.jade: 'jade',
  UpdateProfileDtoCampColorIdEnum.violet: 'violet',
  UpdateProfileDtoCampColorIdEnum.rose: 'rose',
  UpdateProfileDtoCampColorIdEnum.coral: 'coral',
  UpdateProfileDtoCampColorIdEnum.turquoise: 'turquoise',
  UpdateProfileDtoCampColorIdEnum.citron: 'citron',
};
