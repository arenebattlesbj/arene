// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CodeDtoCWProxy {
  CodeDto code(String code);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CodeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CodeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CodeDto call({String code});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCodeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCodeDto.copyWith.fieldName(...)`
class _$CodeDtoCWProxyImpl implements _$CodeDtoCWProxy {
  const _$CodeDtoCWProxyImpl(this._value);

  final CodeDto _value;

  @override
  CodeDto code(String code) => this(code: code);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CodeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CodeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CodeDto call({Object? code = const $CopyWithPlaceholder()}) {
    return CodeDto(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $CodeDtoCopyWith on CodeDto {
  /// Returns a callable class that can be used as follows: `instanceOfCodeDto.copyWith(...)` or like so:`instanceOfCodeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CodeDtoCWProxy get copyWith => _$CodeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CodeDto _$CodeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CodeDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code']);
      final val = CodeDto(code: $checkedConvert('code', (v) => v as String));
      return val;
    });

Map<String, dynamic> _$CodeDtoToJson(CodeDto instance) => <String, dynamic>{
  'code': instance.code,
};
