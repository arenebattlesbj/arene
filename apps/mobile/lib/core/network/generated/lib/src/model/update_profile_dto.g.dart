// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_profile_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateProfileDtoCWProxy {
  UpdateProfileDto category(Object? category);

  UpdateProfileDto presentation(Object? presentation);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateProfileDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateProfileDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateProfileDto call({Object? category, Object? presentation});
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
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateProfileDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateProfileDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateProfileDto call({
    Object? category = const $CopyWithPlaceholder(),
    Object? presentation = const $CopyWithPlaceholder(),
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
      );
      return val;
    });

Map<String, dynamic> _$UpdateProfileDtoToJson(UpdateProfileDto instance) =>
    <String, dynamic>{
      'category': ?instance.category,
      'presentation': ?instance.presentation,
    };
