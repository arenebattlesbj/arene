// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_reminder_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleReminderResponseCWProxy {
  BattleReminderResponse reminded(bool reminded);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleReminderResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleReminderResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleReminderResponse call({bool reminded});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleReminderResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleReminderResponse.copyWith.fieldName(...)`
class _$BattleReminderResponseCWProxyImpl
    implements _$BattleReminderResponseCWProxy {
  const _$BattleReminderResponseCWProxyImpl(this._value);

  final BattleReminderResponse _value;

  @override
  BattleReminderResponse reminded(bool reminded) => this(reminded: reminded);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleReminderResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleReminderResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleReminderResponse call({
    Object? reminded = const $CopyWithPlaceholder(),
  }) {
    return BattleReminderResponse(
      reminded: reminded == const $CopyWithPlaceholder()
          ? _value.reminded
          // ignore: cast_nullable_to_non_nullable
          : reminded as bool,
    );
  }
}

extension $BattleReminderResponseCopyWith on BattleReminderResponse {
  /// Returns a callable class that can be used as follows: `instanceOfBattleReminderResponse.copyWith(...)` or like so:`instanceOfBattleReminderResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleReminderResponseCWProxy get copyWith =>
      _$BattleReminderResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleReminderResponse _$BattleReminderResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BattleReminderResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reminded']);
  final val = BattleReminderResponse(
    reminded: $checkedConvert('reminded', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BattleReminderResponseToJson(
  BattleReminderResponse instance,
) => <String, dynamic>{'reminded': instance.reminded};
