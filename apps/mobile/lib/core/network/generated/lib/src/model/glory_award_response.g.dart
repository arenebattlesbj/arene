// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'glory_award_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GloryAwardResponseCWProxy {
  GloryAwardResponse code(String code);

  GloryAwardResponse kind(GloryAwardResponseKindEnum kind);

  GloryAwardResponse family(GloryAwardResponseFamilyEnum family);

  GloryAwardResponse name(String name);

  GloryAwardResponse condition(String condition);

  GloryAwardResponse awardedAt(DateTime awardedAt);

  GloryAwardResponse seasonKey(String seasonKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryAwardResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryAwardResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryAwardResponse call({
    String code,
    GloryAwardResponseKindEnum kind,
    GloryAwardResponseFamilyEnum family,
    String name,
    String condition,
    DateTime awardedAt,
    String seasonKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGloryAwardResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGloryAwardResponse.copyWith.fieldName(...)`
class _$GloryAwardResponseCWProxyImpl implements _$GloryAwardResponseCWProxy {
  const _$GloryAwardResponseCWProxyImpl(this._value);

  final GloryAwardResponse _value;

  @override
  GloryAwardResponse code(String code) => this(code: code);

  @override
  GloryAwardResponse kind(GloryAwardResponseKindEnum kind) => this(kind: kind);

  @override
  GloryAwardResponse family(GloryAwardResponseFamilyEnum family) =>
      this(family: family);

  @override
  GloryAwardResponse name(String name) => this(name: name);

  @override
  GloryAwardResponse condition(String condition) => this(condition: condition);

  @override
  GloryAwardResponse awardedAt(DateTime awardedAt) =>
      this(awardedAt: awardedAt);

  @override
  GloryAwardResponse seasonKey(String seasonKey) => this(seasonKey: seasonKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryAwardResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryAwardResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryAwardResponse call({
    Object? code = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? family = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? condition = const $CopyWithPlaceholder(),
    Object? awardedAt = const $CopyWithPlaceholder(),
    Object? seasonKey = const $CopyWithPlaceholder(),
  }) {
    return GloryAwardResponse(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as GloryAwardResponseKindEnum,
      family: family == const $CopyWithPlaceholder()
          ? _value.family
          // ignore: cast_nullable_to_non_nullable
          : family as GloryAwardResponseFamilyEnum,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      condition: condition == const $CopyWithPlaceholder()
          ? _value.condition
          // ignore: cast_nullable_to_non_nullable
          : condition as String,
      awardedAt: awardedAt == const $CopyWithPlaceholder()
          ? _value.awardedAt
          // ignore: cast_nullable_to_non_nullable
          : awardedAt as DateTime,
      seasonKey: seasonKey == const $CopyWithPlaceholder()
          ? _value.seasonKey
          // ignore: cast_nullable_to_non_nullable
          : seasonKey as String,
    );
  }
}

extension $GloryAwardResponseCopyWith on GloryAwardResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGloryAwardResponse.copyWith(...)` or like so:`instanceOfGloryAwardResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GloryAwardResponseCWProxy get copyWith =>
      _$GloryAwardResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GloryAwardResponse _$GloryAwardResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GloryAwardResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'code',
          'kind',
          'family',
          'name',
          'condition',
          'awardedAt',
          'seasonKey',
        ],
      );
      final val = GloryAwardResponse(
        code: $checkedConvert('code', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$GloryAwardResponseKindEnumEnumMap, v),
        ),
        family: $checkedConvert(
          'family',
          (v) => $enumDecode(_$GloryAwardResponseFamilyEnumEnumMap, v),
        ),
        name: $checkedConvert('name', (v) => v as String),
        condition: $checkedConvert('condition', (v) => v as String),
        awardedAt: $checkedConvert(
          'awardedAt',
          (v) => DateTime.parse(v as String),
        ),
        seasonKey: $checkedConvert('seasonKey', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$GloryAwardResponseToJson(GloryAwardResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'kind': _$GloryAwardResponseKindEnumEnumMap[instance.kind]!,
      'family': _$GloryAwardResponseFamilyEnumEnumMap[instance.family]!,
      'name': instance.name,
      'condition': instance.condition,
      'awardedAt': instance.awardedAt.toIso8601String(),
      'seasonKey': instance.seasonKey,
    };

const _$GloryAwardResponseKindEnumEnumMap = {
  GloryAwardResponseKindEnum.badge: 'badge',
  GloryAwardResponseKindEnum.trophy: 'trophy',
  GloryAwardResponseKindEnum.title: 'title',
};

const _$GloryAwardResponseFamilyEnumEnumMap = {
  GloryAwardResponseFamilyEnum.creator: 'creator',
  GloryAwardResponseFamilyEnum.voter: 'voter',
  GloryAwardResponseFamilyEnum.tribe: 'tribe',
};
