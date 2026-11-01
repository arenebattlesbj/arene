// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderate_content_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ModerateContentDtoCWProxy {
  ModerateContentDto approved(bool approved);

  ModerateContentDto reason(String? reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerateContentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerateContentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerateContentDto call({bool approved, String? reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfModerateContentDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfModerateContentDto.copyWith.fieldName(...)`
class _$ModerateContentDtoCWProxyImpl implements _$ModerateContentDtoCWProxy {
  const _$ModerateContentDtoCWProxyImpl(this._value);

  final ModerateContentDto _value;

  @override
  ModerateContentDto approved(bool approved) => this(approved: approved);

  @override
  ModerateContentDto reason(String? reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerateContentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerateContentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerateContentDto call({
    Object? approved = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return ModerateContentDto(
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

extension $ModerateContentDtoCopyWith on ModerateContentDto {
  /// Returns a callable class that can be used as follows: `instanceOfModerateContentDto.copyWith(...)` or like so:`instanceOfModerateContentDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ModerateContentDtoCWProxy get copyWith =>
      _$ModerateContentDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ModerateContentDto _$ModerateContentDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ModerateContentDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['approved']);
      final val = ModerateContentDto(
        approved: $checkedConvert('approved', (v) => v as bool),
        reason: $checkedConvert('reason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ModerateContentDtoToJson(ModerateContentDto instance) =>
    <String, dynamic>{
      'approved': instance.approved,
      'reason': ?instance.reason,
    };
