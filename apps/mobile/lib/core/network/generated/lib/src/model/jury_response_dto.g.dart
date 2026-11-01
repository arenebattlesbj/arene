// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jury_response_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$JuryResponseDtoCWProxy {
  JuryResponseDto response(JuryResponseDtoResponseEnum response);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryResponseDto call({JuryResponseDtoResponseEnum response});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfJuryResponseDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfJuryResponseDto.copyWith.fieldName(...)`
class _$JuryResponseDtoCWProxyImpl implements _$JuryResponseDtoCWProxy {
  const _$JuryResponseDtoCWProxyImpl(this._value);

  final JuryResponseDto _value;

  @override
  JuryResponseDto response(JuryResponseDtoResponseEnum response) =>
      this(response: response);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryResponseDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryResponseDto(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryResponseDto call({Object? response = const $CopyWithPlaceholder()}) {
    return JuryResponseDto(
      response: response == const $CopyWithPlaceholder()
          ? _value.response
          // ignore: cast_nullable_to_non_nullable
          : response as JuryResponseDtoResponseEnum,
    );
  }
}

extension $JuryResponseDtoCopyWith on JuryResponseDto {
  /// Returns a callable class that can be used as follows: `instanceOfJuryResponseDto.copyWith(...)` or like so:`instanceOfJuryResponseDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$JuryResponseDtoCWProxy get copyWith => _$JuryResponseDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JuryResponseDto _$JuryResponseDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('JuryResponseDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['response']);
      final val = JuryResponseDto(
        response: $checkedConvert(
          'response',
          (v) => $enumDecode(_$JuryResponseDtoResponseEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$JuryResponseDtoToJson(JuryResponseDto instance) =>
    <String, dynamic>{
      'response': _$JuryResponseDtoResponseEnumEnumMap[instance.response]!,
    };

const _$JuryResponseDtoResponseEnumEnumMap = {
  JuryResponseDtoResponseEnum.accept: 'accept',
  JuryResponseDtoResponseEnum.decline: 'decline',
};
