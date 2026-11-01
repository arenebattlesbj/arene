// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'round_result_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoundResultResponseCWProxy {
  RoundResultResponse winner(RoundResultResponseWinnerEnum? winner);

  RoundResultResponse publicShareA(int publicShareA);

  RoundResultResponse juryShareA(int juryShareA);

  RoundResultResponse scoreA(int scoreA);

  RoundResultResponse scoreB(int scoreB);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoundResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoundResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RoundResultResponse call({
    RoundResultResponseWinnerEnum? winner,
    int publicShareA,
    int juryShareA,
    int scoreA,
    int scoreB,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoundResultResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoundResultResponse.copyWith.fieldName(...)`
class _$RoundResultResponseCWProxyImpl implements _$RoundResultResponseCWProxy {
  const _$RoundResultResponseCWProxyImpl(this._value);

  final RoundResultResponse _value;

  @override
  RoundResultResponse winner(RoundResultResponseWinnerEnum? winner) =>
      this(winner: winner);

  @override
  RoundResultResponse publicShareA(int publicShareA) =>
      this(publicShareA: publicShareA);

  @override
  RoundResultResponse juryShareA(int juryShareA) =>
      this(juryShareA: juryShareA);

  @override
  RoundResultResponse scoreA(int scoreA) => this(scoreA: scoreA);

  @override
  RoundResultResponse scoreB(int scoreB) => this(scoreB: scoreB);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoundResultResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoundResultResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RoundResultResponse call({
    Object? winner = const $CopyWithPlaceholder(),
    Object? publicShareA = const $CopyWithPlaceholder(),
    Object? juryShareA = const $CopyWithPlaceholder(),
    Object? scoreA = const $CopyWithPlaceholder(),
    Object? scoreB = const $CopyWithPlaceholder(),
  }) {
    return RoundResultResponse(
      winner: winner == const $CopyWithPlaceholder()
          ? _value.winner
          // ignore: cast_nullable_to_non_nullable
          : winner as RoundResultResponseWinnerEnum?,
      publicShareA: publicShareA == const $CopyWithPlaceholder()
          ? _value.publicShareA
          // ignore: cast_nullable_to_non_nullable
          : publicShareA as int,
      juryShareA: juryShareA == const $CopyWithPlaceholder()
          ? _value.juryShareA
          // ignore: cast_nullable_to_non_nullable
          : juryShareA as int,
      scoreA: scoreA == const $CopyWithPlaceholder()
          ? _value.scoreA
          // ignore: cast_nullable_to_non_nullable
          : scoreA as int,
      scoreB: scoreB == const $CopyWithPlaceholder()
          ? _value.scoreB
          // ignore: cast_nullable_to_non_nullable
          : scoreB as int,
    );
  }
}

extension $RoundResultResponseCopyWith on RoundResultResponse {
  /// Returns a callable class that can be used as follows: `instanceOfRoundResultResponse.copyWith(...)` or like so:`instanceOfRoundResultResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoundResultResponseCWProxy get copyWith =>
      _$RoundResultResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoundResultResponse _$RoundResultResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoundResultResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'winner',
          'publicShareA',
          'juryShareA',
          'scoreA',
          'scoreB',
        ],
      );
      final val = RoundResultResponse(
        winner: $checkedConvert(
          'winner',
          (v) => $enumDecodeNullable(_$RoundResultResponseWinnerEnumEnumMap, v),
        ),
        publicShareA: $checkedConvert(
          'publicShareA',
          (v) => (v as num).toInt(),
        ),
        juryShareA: $checkedConvert('juryShareA', (v) => (v as num).toInt()),
        scoreA: $checkedConvert('scoreA', (v) => (v as num).toInt()),
        scoreB: $checkedConvert('scoreB', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$RoundResultResponseToJson(
  RoundResultResponse instance,
) => <String, dynamic>{
  'winner': _$RoundResultResponseWinnerEnumEnumMap[instance.winner],
  'publicShareA': instance.publicShareA,
  'juryShareA': instance.juryShareA,
  'scoreA': instance.scoreA,
  'scoreB': instance.scoreB,
};

const _$RoundResultResponseWinnerEnumEnumMap = {
  RoundResultResponseWinnerEnum.A: 'A',
  RoundResultResponseWinnerEnum.B: 'B',
};
