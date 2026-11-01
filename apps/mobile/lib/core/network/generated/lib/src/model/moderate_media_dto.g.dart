// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderate_media_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ModerateMediaDtoCWProxy {
  ModerateMediaDto approved(bool approved);

  ModerateMediaDto reason(String? reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerateMediaDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerateMediaDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerateMediaDto call({bool approved, String? reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfModerateMediaDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfModerateMediaDto.copyWith.fieldName(...)`
class _$ModerateMediaDtoCWProxyImpl implements _$ModerateMediaDtoCWProxy {
  const _$ModerateMediaDtoCWProxyImpl(this._value);

  final ModerateMediaDto _value;

  @override
  ModerateMediaDto approved(bool approved) => this(approved: approved);

  @override
  ModerateMediaDto reason(String? reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerateMediaDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerateMediaDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerateMediaDto call({
    Object? approved = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return ModerateMediaDto(
      approved: approved == const $CopyWithPlaceholder()
          ? _value.approved
          // ignore: cast_nullable_to_non_nullable
          : approved as bool,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
    );
  }
}

extension $ModerateMediaDtoCopyWith on ModerateMediaDto {
  /// Returns a callable class that can be used as follows: `instanceOfModerateMediaDto.copyWith(...)` or like so:`instanceOfModerateMediaDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ModerateMediaDtoCWProxy get copyWith => _$ModerateMediaDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ModerateMediaDto _$ModerateMediaDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ModerateMediaDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['approved']);
      final val = ModerateMediaDto(
        approved: $checkedConvert('approved', (v) => v as bool),
        reason: $checkedConvert('reason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ModerateMediaDtoToJson(ModerateMediaDto instance) =>
    <String, dynamic>{
      'approved': instance.approved,
      'reason': ?instance.reason,
    };
