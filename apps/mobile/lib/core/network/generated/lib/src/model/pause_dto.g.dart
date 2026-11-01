// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pause_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PauseDtoCWProxy {
  PauseDto reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PauseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PauseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PauseDto call({String reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPauseDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPauseDto.copyWith.fieldName(...)`
class _$PauseDtoCWProxyImpl implements _$PauseDtoCWProxy {
  const _$PauseDtoCWProxyImpl(this._value);

  final PauseDto _value;

  @override
  PauseDto reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PauseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PauseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PauseDto call({Object? reason = const $CopyWithPlaceholder()}) {
    return PauseDto(
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $PauseDtoCopyWith on PauseDto {
  /// Returns a callable class that can be used as follows: `instanceOfPauseDto.copyWith(...)` or like so:`instanceOfPauseDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PauseDtoCWProxy get copyWith => _$PauseDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PauseDto _$PauseDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'PauseDto',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['reason']);
    final val = PauseDto(reason: $checkedConvert('reason', (v) => v as String));
    return val;
  },
);

Map<String, dynamic> _$PauseDtoToJson(PauseDto instance) => <String, dynamic>{
  'reason': instance.reason,
};
