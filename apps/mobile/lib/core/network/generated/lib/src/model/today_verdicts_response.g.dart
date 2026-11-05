// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_verdicts_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TodayVerdictsResponseCWProxy {
  TodayVerdictsResponse items(List<TodayVerdictItemResponse> items);

  TodayVerdictsResponse nextCursor(String? nextCursor);

  TodayVerdictsResponse summary(TodayVerdictSummaryResponse summary);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayVerdictsResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayVerdictsResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayVerdictsResponse call({
    List<TodayVerdictItemResponse> items,
    String? nextCursor,
    TodayVerdictSummaryResponse summary,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTodayVerdictsResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTodayVerdictsResponse.copyWith.fieldName(...)`
class _$TodayVerdictsResponseCWProxyImpl
    implements _$TodayVerdictsResponseCWProxy {
  const _$TodayVerdictsResponseCWProxyImpl(this._value);

  final TodayVerdictsResponse _value;

  @override
  TodayVerdictsResponse items(List<TodayVerdictItemResponse> items) =>
      this(items: items);

  @override
  TodayVerdictsResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  TodayVerdictsResponse summary(TodayVerdictSummaryResponse summary) =>
      this(summary: summary);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayVerdictsResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayVerdictsResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayVerdictsResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? summary = const $CopyWithPlaceholder(),
  }) {
    return TodayVerdictsResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<TodayVerdictItemResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      summary: summary == const $CopyWithPlaceholder()
          ? _value.summary
          // ignore: cast_nullable_to_non_nullable
          : summary as TodayVerdictSummaryResponse,
    );
  }
}

extension $TodayVerdictsResponseCopyWith on TodayVerdictsResponse {
  /// Returns a callable class that can be used as follows: `instanceOfTodayVerdictsResponse.copyWith(...)` or like so:`instanceOfTodayVerdictsResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TodayVerdictsResponseCWProxy get copyWith =>
      _$TodayVerdictsResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodayVerdictsResponse _$TodayVerdictsResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TodayVerdictsResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor', 'summary']);
  final val = TodayVerdictsResponse(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => TodayVerdictItemResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
    summary: $checkedConvert(
      'summary',
      (v) => TodayVerdictSummaryResponse.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$TodayVerdictsResponseToJson(
  TodayVerdictsResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
  'summary': instance.summary.toJson(),
};
