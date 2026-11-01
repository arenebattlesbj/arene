// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jury_score_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$JuryScoreDtoCWProxy {
  JuryScoreDto jurorId(String jurorId);

  JuryScoreDto scoreA(num scoreA);

  JuryScoreDto scoreB(num scoreB);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryScoreDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryScoreDto(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryScoreDto call({String jurorId, num scoreA, num scoreB});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfJuryScoreDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfJuryScoreDto.copyWith.fieldName(...)`
class _$JuryScoreDtoCWProxyImpl implements _$JuryScoreDtoCWProxy {
  const _$JuryScoreDtoCWProxyImpl(this._value);

  final JuryScoreDto _value;

  @override
  JuryScoreDto jurorId(String jurorId) => this(jurorId: jurorId);

  @override
  JuryScoreDto scoreA(num scoreA) => this(scoreA: scoreA);

  @override
  JuryScoreDto scoreB(num scoreB) => this(scoreB: scoreB);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `JuryScoreDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// JuryScoreDto(...).copyWith(id: 12, name: "My name")
  /// ````
  JuryScoreDto call({
    Object? jurorId = const $CopyWithPlaceholder(),
    Object? scoreA = const $CopyWithPlaceholder(),
    Object? scoreB = const $CopyWithPlaceholder(),
  }) {
    return JuryScoreDto(
      jurorId: jurorId == const $CopyWithPlaceholder()
          ? _value.jurorId
          // ignore: cast_nullable_to_non_nullable
          : jurorId as String,
      scoreA: scoreA == const $CopyWithPlaceholder()
          ? _value.scoreA
          // ignore: cast_nullable_to_non_nullable
          : scoreA as num,
      scoreB: scoreB == const $CopyWithPlaceholder()
          ? _value.scoreB
          // ignore: cast_nullable_to_non_nullable
          : scoreB as num,
    );
  }
}

extension $JuryScoreDtoCopyWith on JuryScoreDto {
  /// Returns a callable class that can be used as follows: `instanceOfJuryScoreDto.copyWith(...)` or like so:`instanceOfJuryScoreDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$JuryScoreDtoCWProxy get copyWith => _$JuryScoreDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JuryScoreDto _$JuryScoreDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('JuryScoreDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['jurorId', 'scoreA', 'scoreB']);
      final val = JuryScoreDto(
        jurorId: $checkedConvert('jurorId', (v) => v as String),
        scoreA: $checkedConvert('scoreA', (v) => v as num),
        scoreB: $checkedConvert('scoreB', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$JuryScoreDtoToJson(JuryScoreDto instance) =>
    <String, dynamic>{
      'jurorId': instance.jurorId,
      'scoreA': instance.scoreA,
      'scoreB': instance.scoreB,
    };
