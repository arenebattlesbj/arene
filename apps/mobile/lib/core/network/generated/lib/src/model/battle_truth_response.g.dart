// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_truth_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleTruthResponseCWProxy {
  BattleTruthResponse verdictId(String verdictId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTruthResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTruthResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTruthResponse call({String verdictId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleTruthResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleTruthResponse.copyWith.fieldName(...)`
class _$BattleTruthResponseCWProxyImpl implements _$BattleTruthResponseCWProxy {
  const _$BattleTruthResponseCWProxyImpl(this._value);

  final BattleTruthResponse _value;

  @override
  BattleTruthResponse verdictId(String verdictId) => this(verdictId: verdictId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleTruthResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleTruthResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleTruthResponse call({Object? verdictId = const $CopyWithPlaceholder()}) {
    return BattleTruthResponse(
      verdictId: verdictId == const $CopyWithPlaceholder()
          ? _value.verdictId
          // ignore: cast_nullable_to_non_nullable
          : verdictId as String,
    );
  }
}

extension $BattleTruthResponseCopyWith on BattleTruthResponse {
  /// Returns a callable class that can be used as follows: `instanceOfBattleTruthResponse.copyWith(...)` or like so:`instanceOfBattleTruthResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleTruthResponseCWProxy get copyWith =>
      _$BattleTruthResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleTruthResponse _$BattleTruthResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BattleTruthResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['verdictId']);
      final val = BattleTruthResponse(
        verdictId: $checkedConvert('verdictId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BattleTruthResponseToJson(
  BattleTruthResponse instance,
) => <String, dynamic>{'verdictId': instance.verdictId};
