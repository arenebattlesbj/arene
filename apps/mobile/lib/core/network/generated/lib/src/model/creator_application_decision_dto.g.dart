// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'creator_application_decision_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatorApplicationDecisionDtoCWProxy {
  CreatorApplicationDecisionDto decision(
    CreatorApplicationDecisionDtoDecisionEnum decision,
  );

  CreatorApplicationDecisionDto reason(String? reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorApplicationDecisionDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorApplicationDecisionDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorApplicationDecisionDto call({
    CreatorApplicationDecisionDtoDecisionEnum decision,
    String? reason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatorApplicationDecisionDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatorApplicationDecisionDto.copyWith.fieldName(...)`
class _$CreatorApplicationDecisionDtoCWProxyImpl
    implements _$CreatorApplicationDecisionDtoCWProxy {
  const _$CreatorApplicationDecisionDtoCWProxyImpl(this._value);

  final CreatorApplicationDecisionDto _value;

  @override
  CreatorApplicationDecisionDto decision(
    CreatorApplicationDecisionDtoDecisionEnum decision,
  ) => this(decision: decision);

  @override
  CreatorApplicationDecisionDto reason(String? reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatorApplicationDecisionDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatorApplicationDecisionDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatorApplicationDecisionDto call({
    Object? decision = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return CreatorApplicationDecisionDto(
      decision: decision == const $CopyWithPlaceholder()
          ? _value.decision
          // ignore: cast_nullable_to_non_nullable
          : decision as CreatorApplicationDecisionDtoDecisionEnum,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
    );
  }
}

extension $CreatorApplicationDecisionDtoCopyWith
    on CreatorApplicationDecisionDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreatorApplicationDecisionDto.copyWith(...)` or like so:`instanceOfCreatorApplicationDecisionDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatorApplicationDecisionDtoCWProxy get copyWith =>
      _$CreatorApplicationDecisionDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatorApplicationDecisionDto _$CreatorApplicationDecisionDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreatorApplicationDecisionDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['decision']);
  final val = CreatorApplicationDecisionDto(
    decision: $checkedConvert(
      'decision',
      (v) => $enumDecode(_$CreatorApplicationDecisionDtoDecisionEnumEnumMap, v),
    ),
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CreatorApplicationDecisionDtoToJson(
  CreatorApplicationDecisionDto instance,
) => <String, dynamic>{
  'decision':
      _$CreatorApplicationDecisionDtoDecisionEnumEnumMap[instance.decision]!,
  'reason': ?instance.reason,
};

const _$CreatorApplicationDecisionDtoDecisionEnumEnumMap = {
  CreatorApplicationDecisionDtoDecisionEnum.accept: 'accept',
  CreatorApplicationDecisionDtoDecisionEnum.reject: 'reject',
};
