// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_verdict_summary_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TodayVerdictSummaryResponseCWProxy {
  TodayVerdictSummaryResponse correctPredictions(num correctPredictions);

  TodayVerdictSummaryResponse totalPredictions(num totalPredictions);

  TodayVerdictSummaryResponse flairEarned(num flairEarned);

  TodayVerdictSummaryResponse text(String text);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayVerdictSummaryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayVerdictSummaryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayVerdictSummaryResponse call({
    num correctPredictions,
    num totalPredictions,
    num flairEarned,
    String text,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTodayVerdictSummaryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTodayVerdictSummaryResponse.copyWith.fieldName(...)`
class _$TodayVerdictSummaryResponseCWProxyImpl
    implements _$TodayVerdictSummaryResponseCWProxy {
  const _$TodayVerdictSummaryResponseCWProxyImpl(this._value);

  final TodayVerdictSummaryResponse _value;

  @override
  TodayVerdictSummaryResponse correctPredictions(num correctPredictions) =>
      this(correctPredictions: correctPredictions);

  @override
  TodayVerdictSummaryResponse totalPredictions(num totalPredictions) =>
      this(totalPredictions: totalPredictions);

  @override
  TodayVerdictSummaryResponse flairEarned(num flairEarned) =>
      this(flairEarned: flairEarned);

  @override
  TodayVerdictSummaryResponse text(String text) => this(text: text);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayVerdictSummaryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayVerdictSummaryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayVerdictSummaryResponse call({
    Object? correctPredictions = const $CopyWithPlaceholder(),
    Object? totalPredictions = const $CopyWithPlaceholder(),
    Object? flairEarned = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return TodayVerdictSummaryResponse(
      correctPredictions: correctPredictions == const $CopyWithPlaceholder()
          ? _value.correctPredictions
          // ignore: cast_nullable_to_non_nullable
          : correctPredictions as num,
      totalPredictions: totalPredictions == const $CopyWithPlaceholder()
          ? _value.totalPredictions
          // ignore: cast_nullable_to_non_nullable
          : totalPredictions as num,
      flairEarned: flairEarned == const $CopyWithPlaceholder()
          ? _value.flairEarned
          // ignore: cast_nullable_to_non_nullable
          : flairEarned as num,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $TodayVerdictSummaryResponseCopyWith on TodayVerdictSummaryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfTodayVerdictSummaryResponse.copyWith(...)` or like so:`instanceOfTodayVerdictSummaryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TodayVerdictSummaryResponseCWProxy get copyWith =>
      _$TodayVerdictSummaryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodayVerdictSummaryResponse _$TodayVerdictSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TodayVerdictSummaryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'correctPredictions',
      'totalPredictions',
      'flairEarned',
      'text',
    ],
  );
  final val = TodayVerdictSummaryResponse(
    correctPredictions: $checkedConvert('correctPredictions', (v) => v as num),
    totalPredictions: $checkedConvert('totalPredictions', (v) => v as num),
    flairEarned: $checkedConvert('flairEarned', (v) => v as num),
    text: $checkedConvert('text', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$TodayVerdictSummaryResponseToJson(
  TodayVerdictSummaryResponse instance,
) => <String, dynamic>{
  'correctPredictions': instance.correctPredictions,
  'totalPredictions': instance.totalPredictions,
  'flairEarned': instance.flairEarned,
  'text': instance.text,
};
