// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_violation_error.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RuleViolationErrorCWProxy {
  RuleViolationError code(String code);

  RuleViolationError message(String message);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RuleViolationError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RuleViolationError(...).copyWith(id: 12, name: "My name")
  /// ````
  RuleViolationError call({String code, String message});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRuleViolationError.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRuleViolationError.copyWith.fieldName(...)`
class _$RuleViolationErrorCWProxyImpl implements _$RuleViolationErrorCWProxy {
  const _$RuleViolationErrorCWProxyImpl(this._value);

  final RuleViolationError _value;

  @override
  RuleViolationError code(String code) => this(code: code);

  @override
  RuleViolationError message(String message) => this(message: message);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RuleViolationError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RuleViolationError(...).copyWith(id: 12, name: "My name")
  /// ````
  RuleViolationError call({
    Object? code = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
  }) {
    return RuleViolationError(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
    );
  }
}

extension $RuleViolationErrorCopyWith on RuleViolationError {
  /// Returns a callable class that can be used as follows: `instanceOfRuleViolationError.copyWith(...)` or like so:`instanceOfRuleViolationError.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RuleViolationErrorCWProxy get copyWith =>
      _$RuleViolationErrorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RuleViolationError _$RuleViolationErrorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RuleViolationError', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'message']);
      final val = RuleViolationError(
        code: $checkedConvert('code', (v) => v as String),
        message: $checkedConvert('message', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RuleViolationErrorToJson(RuleViolationError instance) =>
    <String, dynamic>{'code': instance.code, 'message': instance.message};
