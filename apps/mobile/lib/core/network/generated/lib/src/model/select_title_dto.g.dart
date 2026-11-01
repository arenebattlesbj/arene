// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'select_title_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SelectTitleDtoCWProxy {
  SelectTitleDto titleCode(String titleCode);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SelectTitleDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SelectTitleDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SelectTitleDto call({String titleCode});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSelectTitleDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSelectTitleDto.copyWith.fieldName(...)`
class _$SelectTitleDtoCWProxyImpl implements _$SelectTitleDtoCWProxy {
  const _$SelectTitleDtoCWProxyImpl(this._value);

  final SelectTitleDto _value;

  @override
  SelectTitleDto titleCode(String titleCode) => this(titleCode: titleCode);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SelectTitleDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SelectTitleDto(...).copyWith(id: 12, name: "My name")
  /// ````
  SelectTitleDto call({Object? titleCode = const $CopyWithPlaceholder()}) {
    return SelectTitleDto(
      titleCode: titleCode == const $CopyWithPlaceholder()
          ? _value.titleCode
          // ignore: cast_nullable_to_non_nullable
          : titleCode as String,
    );
  }
}

extension $SelectTitleDtoCopyWith on SelectTitleDto {
  /// Returns a callable class that can be used as follows: `instanceOfSelectTitleDto.copyWith(...)` or like so:`instanceOfSelectTitleDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SelectTitleDtoCWProxy get copyWith => _$SelectTitleDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SelectTitleDto _$SelectTitleDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SelectTitleDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['titleCode']);
      final val = SelectTitleDto(
        titleCode: $checkedConvert('titleCode', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SelectTitleDtoToJson(SelectTitleDto instance) =>
    <String, dynamic>{'titleCode': instance.titleCode};
