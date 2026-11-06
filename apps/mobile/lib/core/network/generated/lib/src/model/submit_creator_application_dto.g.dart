// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_creator_application_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubmitCreatorApplicationDtoCWProxy {
  SubmitCreatorApplicationDto creatorName(String creatorName);

  SubmitCreatorApplicationDto category(String category);

  SubmitCreatorApplicationDto mediaId(String mediaId);

  SubmitCreatorApplicationDto rulesAccepted(bool rulesAccepted);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SubmitCreatorApplicationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SubmitCreatorApplicationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SubmitCreatorApplicationDto call({
    String creatorName,
    String category,
    String mediaId,
    bool rulesAccepted,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSubmitCreatorApplicationDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSubmitCreatorApplicationDto.copyWith.fieldName(...)`
class _$SubmitCreatorApplicationDtoCWProxyImpl
    implements _$SubmitCreatorApplicationDtoCWProxy {
  const _$SubmitCreatorApplicationDtoCWProxyImpl(this._value);

  final SubmitCreatorApplicationDto _value;

  @override
  SubmitCreatorApplicationDto creatorName(String creatorName) =>
      this(creatorName: creatorName);

  @override
  SubmitCreatorApplicationDto category(String category) =>
      this(category: category);

  @override
  SubmitCreatorApplicationDto mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  SubmitCreatorApplicationDto rulesAccepted(bool rulesAccepted) =>
      this(rulesAccepted: rulesAccepted);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SubmitCreatorApplicationDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SubmitCreatorApplicationDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SubmitCreatorApplicationDto call({
    Object? creatorName = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? rulesAccepted = const $CopyWithPlaceholder(),
  }) {
    return SubmitCreatorApplicationDto(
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
      rulesAccepted: rulesAccepted == const $CopyWithPlaceholder()
          ? _value.rulesAccepted
          // ignore: cast_nullable_to_non_nullable
          : rulesAccepted as bool,
    );
  }
}

extension $SubmitCreatorApplicationDtoCopyWith on SubmitCreatorApplicationDto {
  /// Returns a callable class that can be used as follows: `instanceOfSubmitCreatorApplicationDto.copyWith(...)` or like so:`instanceOfSubmitCreatorApplicationDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubmitCreatorApplicationDtoCWProxy get copyWith =>
      _$SubmitCreatorApplicationDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubmitCreatorApplicationDto _$SubmitCreatorApplicationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubmitCreatorApplicationDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['creatorName', 'category', 'mediaId', 'rulesAccepted'],
  );
  final val = SubmitCreatorApplicationDto(
    creatorName: $checkedConvert('creatorName', (v) => v as String),
    category: $checkedConvert('category', (v) => v as String),
    mediaId: $checkedConvert('mediaId', (v) => v as String),
    rulesAccepted: $checkedConvert('rulesAccepted', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SubmitCreatorApplicationDtoToJson(
  SubmitCreatorApplicationDto instance,
) => <String, dynamic>{
  'creatorName': instance.creatorName,
  'category': instance.category,
  'mediaId': instance.mediaId,
  'rulesAccepted': instance.rulesAccepted,
};
