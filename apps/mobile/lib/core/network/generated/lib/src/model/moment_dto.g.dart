// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moment_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MomentDtoCWProxy {
  MomentDto moment(MomentDtoMomentEnum moment);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MomentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MomentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MomentDto call({MomentDtoMomentEnum moment});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMomentDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMomentDto.copyWith.fieldName(...)`
class _$MomentDtoCWProxyImpl implements _$MomentDtoCWProxy {
  const _$MomentDtoCWProxyImpl(this._value);

  final MomentDto _value;

  @override
  MomentDto moment(MomentDtoMomentEnum moment) => this(moment: moment);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MomentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MomentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MomentDto call({Object? moment = const $CopyWithPlaceholder()}) {
    return MomentDto(
      moment: moment == const $CopyWithPlaceholder()
          ? _value.moment
          // ignore: cast_nullable_to_non_nullable
          : moment as MomentDtoMomentEnum,
    );
  }
}

extension $MomentDtoCopyWith on MomentDto {
  /// Returns a callable class that can be used as follows: `instanceOfMomentDto.copyWith(...)` or like so:`instanceOfMomentDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MomentDtoCWProxy get copyWith => _$MomentDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MomentDto _$MomentDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MomentDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['moment']);
      final val = MomentDto(
        moment: $checkedConvert(
          'moment',
          (v) => $enumDecode(_$MomentDtoMomentEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MomentDtoToJson(MomentDto instance) => <String, dynamic>{
  'moment': _$MomentDtoMomentEnumEnumMap[instance.moment]!,
};

const _$MomentDtoMomentEnumEnumMap = {
  MomentDtoMomentEnum.CREATORS_ENTRANCE: 'CREATORS_ENTRANCE',
  MomentDtoMomentEnum.FINAL_COUNTDOWN: 'FINAL_COUNTDOWN',
};
