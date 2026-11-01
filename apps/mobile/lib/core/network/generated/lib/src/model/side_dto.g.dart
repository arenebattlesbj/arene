// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'side_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SideDtoCWProxy {
  SideDto side(SideDtoSideEnum side);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SideDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SideDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SideDto call({SideDtoSideEnum side});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSideDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSideDto.copyWith.fieldName(...)`
class _$SideDtoCWProxyImpl implements _$SideDtoCWProxy {
  const _$SideDtoCWProxyImpl(this._value);

  final SideDto _value;

  @override
  SideDto side(SideDtoSideEnum side) => this(side: side);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SideDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SideDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SideDto call({Object? side = const $CopyWithPlaceholder()}) {
    return SideDto(
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as SideDtoSideEnum,
    );
  }
}

extension $SideDtoCopyWith on SideDto {
  /// Returns a callable class that can be used as follows: `instanceOfSideDto.copyWith(...)` or like so:`instanceOfSideDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SideDtoCWProxy get copyWith => _$SideDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SideDto _$SideDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SideDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['side']);
      final val = SideDto(
        side: $checkedConvert(
          'side',
          (v) => $enumDecode(_$SideDtoSideEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SideDtoToJson(SideDto instance) => <String, dynamic>{
  'side': _$SideDtoSideEnumEnumMap[instance.side]!,
};

const _$SideDtoSideEnumEnumMap = {
  SideDtoSideEnum.A: 'A',
  SideDtoSideEnum.B: 'B',
};
