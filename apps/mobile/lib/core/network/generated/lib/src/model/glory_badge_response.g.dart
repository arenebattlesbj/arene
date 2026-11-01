// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'glory_badge_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GloryBadgeResponseCWProxy {
  GloryBadgeResponse code(String code);

  GloryBadgeResponse family(GloryBadgeResponseFamilyEnum family);

  GloryBadgeResponse name(String name);

  GloryBadgeResponse condition(String condition);

  GloryBadgeResponse earned(bool earned);

  GloryBadgeResponse rarityPercent(num? rarityPercent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryBadgeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryBadgeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryBadgeResponse call({
    String code,
    GloryBadgeResponseFamilyEnum family,
    String name,
    String condition,
    bool earned,
    num? rarityPercent,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGloryBadgeResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGloryBadgeResponse.copyWith.fieldName(...)`
class _$GloryBadgeResponseCWProxyImpl implements _$GloryBadgeResponseCWProxy {
  const _$GloryBadgeResponseCWProxyImpl(this._value);

  final GloryBadgeResponse _value;

  @override
  GloryBadgeResponse code(String code) => this(code: code);

  @override
  GloryBadgeResponse family(GloryBadgeResponseFamilyEnum family) =>
      this(family: family);

  @override
  GloryBadgeResponse name(String name) => this(name: name);

  @override
  GloryBadgeResponse condition(String condition) => this(condition: condition);

  @override
  GloryBadgeResponse earned(bool earned) => this(earned: earned);

  @override
  GloryBadgeResponse rarityPercent(num? rarityPercent) =>
      this(rarityPercent: rarityPercent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryBadgeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryBadgeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryBadgeResponse call({
    Object? code = const $CopyWithPlaceholder(),
    Object? family = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? condition = const $CopyWithPlaceholder(),
    Object? earned = const $CopyWithPlaceholder(),
    Object? rarityPercent = const $CopyWithPlaceholder(),
  }) {
    return GloryBadgeResponse(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      family: family == const $CopyWithPlaceholder()
          ? _value.family
          // ignore: cast_nullable_to_non_nullable
          : family as GloryBadgeResponseFamilyEnum,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      condition: condition == const $CopyWithPlaceholder()
          ? _value.condition
          // ignore: cast_nullable_to_non_nullable
          : condition as String,
      earned: earned == const $CopyWithPlaceholder()
          ? _value.earned
          // ignore: cast_nullable_to_non_nullable
          : earned as bool,
      rarityPercent: rarityPercent == const $CopyWithPlaceholder()
          ? _value.rarityPercent
          // ignore: cast_nullable_to_non_nullable
          : rarityPercent as num?,
    );
  }
}

extension $GloryBadgeResponseCopyWith on GloryBadgeResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGloryBadgeResponse.copyWith(...)` or like so:`instanceOfGloryBadgeResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GloryBadgeResponseCWProxy get copyWith =>
      _$GloryBadgeResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GloryBadgeResponse _$GloryBadgeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GloryBadgeResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'code',
          'family',
          'name',
          'condition',
          'earned',
          'rarityPercent',
        ],
      );
      final val = GloryBadgeResponse(
        code: $checkedConvert('code', (v) => v as String),
        family: $checkedConvert(
          'family',
          (v) => $enumDecode(_$GloryBadgeResponseFamilyEnumEnumMap, v),
        ),
        name: $checkedConvert('name', (v) => v as String),
        condition: $checkedConvert('condition', (v) => v as String),
        earned: $checkedConvert('earned', (v) => v as bool),
        rarityPercent: $checkedConvert('rarityPercent', (v) => v as num?),
      );
      return val;
    });

Map<String, dynamic> _$GloryBadgeResponseToJson(GloryBadgeResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'family': _$GloryBadgeResponseFamilyEnumEnumMap[instance.family]!,
      'name': instance.name,
      'condition': instance.condition,
      'earned': instance.earned,
      'rarityPercent': instance.rarityPercent,
    };

const _$GloryBadgeResponseFamilyEnumEnumMap = {
  GloryBadgeResponseFamilyEnum.creator: 'creator',
  GloryBadgeResponseFamilyEnum.voter: 'voter',
  GloryBadgeResponseFamilyEnum.tribe: 'tribe',
};
