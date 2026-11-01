// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronostic_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PronosticDtoCWProxy {
  PronosticDto candidateId(String candidateId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PronosticDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PronosticDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PronosticDto call({String candidateId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPronosticDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPronosticDto.copyWith.fieldName(...)`
class _$PronosticDtoCWProxyImpl implements _$PronosticDtoCWProxy {
  const _$PronosticDtoCWProxyImpl(this._value);

  final PronosticDto _value;

  @override
  PronosticDto candidateId(String candidateId) =>
      this(candidateId: candidateId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PronosticDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PronosticDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PronosticDto call({Object? candidateId = const $CopyWithPlaceholder()}) {
    return PronosticDto(
      candidateId: candidateId == const $CopyWithPlaceholder()
          ? _value.candidateId
          // ignore: cast_nullable_to_non_nullable
          : candidateId as String,
    );
  }
}

extension $PronosticDtoCopyWith on PronosticDto {
  /// Returns a callable class that can be used as follows: `instanceOfPronosticDto.copyWith(...)` or like so:`instanceOfPronosticDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PronosticDtoCWProxy get copyWith => _$PronosticDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PronosticDto _$PronosticDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PronosticDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['candidateId']);
      final val = PronosticDto(
        candidateId: $checkedConvert('candidateId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PronosticDtoToJson(PronosticDto instance) =>
    <String, dynamic>{'candidateId': instance.candidateId};
