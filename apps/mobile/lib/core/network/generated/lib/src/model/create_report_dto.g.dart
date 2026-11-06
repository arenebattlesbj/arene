// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_report_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateReportDtoCWProxy {
  CreateReportDto targetType(CreateReportDtoTargetTypeEnum targetType);

  CreateReportDto targetId(String targetId);

  CreateReportDto category(CreateReportDtoCategoryEnum category);

  CreateReportDto comment(String? comment);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateReportDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateReportDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateReportDto call({
    CreateReportDtoTargetTypeEnum targetType,
    String targetId,
    CreateReportDtoCategoryEnum category,
    String? comment,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateReportDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateReportDto.copyWith.fieldName(...)`
class _$CreateReportDtoCWProxyImpl implements _$CreateReportDtoCWProxy {
  const _$CreateReportDtoCWProxyImpl(this._value);

  final CreateReportDto _value;

  @override
  CreateReportDto targetType(CreateReportDtoTargetTypeEnum targetType) =>
      this(targetType: targetType);

  @override
  CreateReportDto targetId(String targetId) => this(targetId: targetId);

  @override
  CreateReportDto category(CreateReportDtoCategoryEnum category) =>
      this(category: category);

  @override
  CreateReportDto comment(String? comment) => this(comment: comment);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateReportDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateReportDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateReportDto call({
    Object? targetType = const $CopyWithPlaceholder(),
    Object? targetId = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? comment = const $CopyWithPlaceholder(),
  }) {
    return CreateReportDto(
      targetType: targetType == const $CopyWithPlaceholder()
          ? _value.targetType
          // ignore: cast_nullable_to_non_nullable
          : targetType as CreateReportDtoTargetTypeEnum,
      targetId: targetId == const $CopyWithPlaceholder()
          ? _value.targetId
          // ignore: cast_nullable_to_non_nullable
          : targetId as String,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as CreateReportDtoCategoryEnum,
      comment: comment == const $CopyWithPlaceholder()
          ? _value.comment
          // ignore: cast_nullable_to_non_nullable
          : comment as String?,
    );
  }
}

extension $CreateReportDtoCopyWith on CreateReportDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateReportDto.copyWith(...)` or like so:`instanceOfCreateReportDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateReportDtoCWProxy get copyWith => _$CreateReportDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateReportDto _$CreateReportDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateReportDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['targetType', 'targetId', 'category'],
      );
      final val = CreateReportDto(
        targetType: $checkedConvert(
          'targetType',
          (v) => $enumDecode(_$CreateReportDtoTargetTypeEnumEnumMap, v),
        ),
        targetId: $checkedConvert('targetId', (v) => v as String),
        category: $checkedConvert(
          'category',
          (v) => $enumDecode(_$CreateReportDtoCategoryEnumEnumMap, v),
        ),
        comment: $checkedConvert('comment', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreateReportDtoToJson(
  CreateReportDto instance,
) => <String, dynamic>{
  'targetType': _$CreateReportDtoTargetTypeEnumEnumMap[instance.targetType]!,
  'targetId': instance.targetId,
  'category': _$CreateReportDtoCategoryEnumEnumMap[instance.category]!,
  'comment': ?instance.comment,
};

const _$CreateReportDtoTargetTypeEnumEnumMap = {
  CreateReportDtoTargetTypeEnum.account: 'account',
  CreateReportDtoTargetTypeEnum.post: 'post',
  CreateReportDtoTargetTypeEnum.story: 'story',
  CreateReportDtoTargetTypeEnum.comment: 'comment',
  CreateReportDtoTargetTypeEnum.duel: 'duel',
  CreateReportDtoTargetTypeEnum.challenge: 'challenge',
};

const _$CreateReportDtoCategoryEnumEnumMap = {
  CreateReportDtoCategoryEnum.harassment: 'harassment',
  CreateReportDtoCategoryEnum.hateDiscrimination: 'hate_discrimination',
  CreateReportDtoCategoryEnum.violenceDanger: 'violence_danger',
  CreateReportDtoCategoryEnum.sexualContent: 'sexual_content',
  CreateReportDtoCategoryEnum.spamScam: 'spam_scam',
  CreateReportDtoCategoryEnum.impersonation: 'impersonation',
  CreateReportDtoCategoryEnum.intellectualProperty: 'intellectual_property',
  CreateReportDtoCategoryEnum.other: 'other',
};
