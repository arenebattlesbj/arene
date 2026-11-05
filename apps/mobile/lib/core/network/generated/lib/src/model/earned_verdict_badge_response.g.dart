// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'earned_verdict_badge_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EarnedVerdictBadgeResponseCWProxy {
  EarnedVerdictBadgeResponse code(String code);

  EarnedVerdictBadgeResponse family(String family);

  EarnedVerdictBadgeResponse name(String name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EarnedVerdictBadgeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EarnedVerdictBadgeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  EarnedVerdictBadgeResponse call({String code, String family, String name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEarnedVerdictBadgeResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEarnedVerdictBadgeResponse.copyWith.fieldName(...)`
class _$EarnedVerdictBadgeResponseCWProxyImpl
    implements _$EarnedVerdictBadgeResponseCWProxy {
  const _$EarnedVerdictBadgeResponseCWProxyImpl(this._value);

  final EarnedVerdictBadgeResponse _value;

  @override
  EarnedVerdictBadgeResponse code(String code) => this(code: code);

  @override
  EarnedVerdictBadgeResponse family(String family) => this(family: family);

  @override
  EarnedVerdictBadgeResponse name(String name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EarnedVerdictBadgeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EarnedVerdictBadgeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  EarnedVerdictBadgeResponse call({
    Object? code = const $CopyWithPlaceholder(),
    Object? family = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return EarnedVerdictBadgeResponse(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      family: family == const $CopyWithPlaceholder()
          ? _value.family
          // ignore: cast_nullable_to_non_nullable
          : family as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $EarnedVerdictBadgeResponseCopyWith on EarnedVerdictBadgeResponse {
  /// Returns a callable class that can be used as follows: `instanceOfEarnedVerdictBadgeResponse.copyWith(...)` or like so:`instanceOfEarnedVerdictBadgeResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EarnedVerdictBadgeResponseCWProxy get copyWith =>
      _$EarnedVerdictBadgeResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EarnedVerdictBadgeResponse _$EarnedVerdictBadgeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EarnedVerdictBadgeResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['code', 'family', 'name']);
  final val = EarnedVerdictBadgeResponse(
    code: $checkedConvert('code', (v) => v as String),
    family: $checkedConvert('family', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$EarnedVerdictBadgeResponseToJson(
  EarnedVerdictBadgeResponse instance,
) => <String, dynamic>{
  'code': instance.code,
  'family': instance.family,
  'name': instance.name,
};
