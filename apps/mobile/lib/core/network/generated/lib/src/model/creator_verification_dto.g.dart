// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'creator_verification_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatorVerificationDtoCWProxy {
  CreatorVerificationDto socialLinks(List<String> socialLinks);

  CreatorVerificationDto followerCount(num followerCount);

  CreatorVerificationDto presentation(String presentation);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorVerificationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorVerificationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorVerificationDto call({
    List<String> socialLinks,
    num followerCount,
    String presentation,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatorVerificationDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatorVerificationDto.copyWith.fieldName(...)`
class _$CreatorVerificationDtoCWProxyImpl
    implements _$CreatorVerificationDtoCWProxy {
  const _$CreatorVerificationDtoCWProxyImpl(this._value);

  final CreatorVerificationDto _value;

  @override
  CreatorVerificationDto socialLinks(List<String> socialLinks) =>
      this(socialLinks: socialLinks);

  @override
  CreatorVerificationDto followerCount(num followerCount) =>
      this(followerCount: followerCount);

  @override
  CreatorVerificationDto presentation(String presentation) =>
      this(presentation: presentation);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorVerificationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorVerificationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorVerificationDto call({
    Object? socialLinks = const $CopyWithPlaceholder(),
    Object? followerCount = const $CopyWithPlaceholder(),
    Object? presentation = const $CopyWithPlaceholder(),
  }) {
    return CreatorVerificationDto(
      socialLinks: socialLinks == const $CopyWithPlaceholder()
          ? _value.socialLinks
          // ignore: cast_nullable_to_non_nullable
          : socialLinks as List<String>,
      followerCount: followerCount == const $CopyWithPlaceholder()
          ? _value.followerCount
          // ignore: cast_nullable_to_non_nullable
          : followerCount as num,
      presentation: presentation == const $CopyWithPlaceholder()
          ? _value.presentation
          // ignore: cast_nullable_to_non_nullable
          : presentation as String,
    );
  }
}

extension $CreatorVerificationDtoCopyWith on CreatorVerificationDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreatorVerificationDto.copyWith(...)` or like so:`instanceOfCreatorVerificationDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatorVerificationDtoCWProxy get copyWith =>
      _$CreatorVerificationDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatorVerificationDto _$CreatorVerificationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreatorVerificationDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['socialLinks', 'followerCount', 'presentation'],
  );
  final val = CreatorVerificationDto(
    socialLinks: $checkedConvert(
      'socialLinks',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    followerCount: $checkedConvert('followerCount', (v) => v as num),
    presentation: $checkedConvert('presentation', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreatorVerificationDtoToJson(
  CreatorVerificationDto instance,
) => <String, dynamic>{
  'socialLinks': instance.socialLinks,
  'followerCount': instance.followerCount,
  'presentation': instance.presentation,
};
