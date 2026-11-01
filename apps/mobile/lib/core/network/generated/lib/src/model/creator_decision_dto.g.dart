// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'creator_decision_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatorDecisionDtoCWProxy {
  CreatorDecisionDto decision(CreatorDecisionDtoDecisionEnum decision);

  CreatorDecisionDto refusalReason(String? refusalReason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorDecisionDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorDecisionDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorDecisionDto call({
    CreatorDecisionDtoDecisionEnum decision,
    String? refusalReason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatorDecisionDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatorDecisionDto.copyWith.fieldName(...)`
class _$CreatorDecisionDtoCWProxyImpl implements _$CreatorDecisionDtoCWProxy {
  const _$CreatorDecisionDtoCWProxyImpl(this._value);

  final CreatorDecisionDto _value;

  @override
  CreatorDecisionDto decision(CreatorDecisionDtoDecisionEnum decision) =>
      this(decision: decision);

  @override
  CreatorDecisionDto refusalReason(String? refusalReason) =>
      this(refusalReason: refusalReason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorDecisionDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorDecisionDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorDecisionDto call({
    Object? decision = const $CopyWithPlaceholder(),
    Object? refusalReason = const $CopyWithPlaceholder(),
  }) {
    return CreatorDecisionDto(
      decision: decision == const $CopyWithPlaceholder()
          ? _value.decision
          // ignore: cast_nullable_to_non_nullable
          : decision as CreatorDecisionDtoDecisionEnum,
      refusalReason: refusalReason == const $CopyWithPlaceholder()
          ? _value.refusalReason
          // ignore: cast_nullable_to_non_nullable
          : refusalReason as String?,
    );
  }
}

extension $CreatorDecisionDtoCopyWith on CreatorDecisionDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreatorDecisionDto.copyWith(...)` or like so:`instanceOfCreatorDecisionDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatorDecisionDtoCWProxy get copyWith =>
      _$CreatorDecisionDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatorDecisionDto _$CreatorDecisionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreatorDecisionDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['decision']);
      final val = CreatorDecisionDto(
        decision: $checkedConvert(
          'decision',
          (v) => $enumDecode(_$CreatorDecisionDtoDecisionEnumEnumMap, v),
        ),
        refusalReason: $checkedConvert('refusalReason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreatorDecisionDtoToJson(CreatorDecisionDto instance) =>
    <String, dynamic>{
      'decision': _$CreatorDecisionDtoDecisionEnumEnumMap[instance.decision]!,
      'refusalReason': ?instance.refusalReason,
    };

const _$CreatorDecisionDtoDecisionEnumEnumMap = {
  CreatorDecisionDtoDecisionEnum.verified: 'verified',
  CreatorDecisionDtoDecisionEnum.refused: 'refused',
};
