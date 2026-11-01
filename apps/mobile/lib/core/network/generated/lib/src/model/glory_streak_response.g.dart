// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'glory_streak_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GloryStreakResponseCWProxy {
  GloryStreakResponse lastActivityDay(DateTime? lastActivityDay);

  GloryStreakResponse voteStreakDays(num voteStreakDays);

  GloryStreakResponse predictionStreak(num predictionStreak);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryStreakResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryStreakResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryStreakResponse call({
    DateTime? lastActivityDay,
    num voteStreakDays,
    num predictionStreak,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGloryStreakResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGloryStreakResponse.copyWith.fieldName(...)`
class _$GloryStreakResponseCWProxyImpl implements _$GloryStreakResponseCWProxy {
  const _$GloryStreakResponseCWProxyImpl(this._value);

  final GloryStreakResponse _value;

  @override
  GloryStreakResponse lastActivityDay(DateTime? lastActivityDay) =>
      this(lastActivityDay: lastActivityDay);

  @override
  GloryStreakResponse voteStreakDays(num voteStreakDays) =>
      this(voteStreakDays: voteStreakDays);

  @override
  GloryStreakResponse predictionStreak(num predictionStreak) =>
      this(predictionStreak: predictionStreak);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GloryStreakResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GloryStreakResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  GloryStreakResponse call({
    Object? lastActivityDay = const $CopyWithPlaceholder(),
    Object? voteStreakDays = const $CopyWithPlaceholder(),
    Object? predictionStreak = const $CopyWithPlaceholder(),
  }) {
    return GloryStreakResponse(
      lastActivityDay: lastActivityDay == const $CopyWithPlaceholder()
          ? _value.lastActivityDay
          // ignore: cast_nullable_to_non_nullable
          : lastActivityDay as DateTime?,
      voteStreakDays: voteStreakDays == const $CopyWithPlaceholder()
          ? _value.voteStreakDays
          // ignore: cast_nullable_to_non_nullable
          : voteStreakDays as num,
      predictionStreak: predictionStreak == const $CopyWithPlaceholder()
          ? _value.predictionStreak
          // ignore: cast_nullable_to_non_nullable
          : predictionStreak as num,
    );
  }
}

extension $GloryStreakResponseCopyWith on GloryStreakResponse {
  /// Returns a callable class that can be used as follows: `instanceOfGloryStreakResponse.copyWith(...)` or like so:`instanceOfGloryStreakResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GloryStreakResponseCWProxy get copyWith =>
      _$GloryStreakResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GloryStreakResponse _$GloryStreakResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GloryStreakResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'lastActivityDay',
          'voteStreakDays',
          'predictionStreak',
        ],
      );
      final val = GloryStreakResponse(
        lastActivityDay: $checkedConvert(
          'lastActivityDay',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        voteStreakDays: $checkedConvert('voteStreakDays', (v) => v as num),
        predictionStreak: $checkedConvert('predictionStreak', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$GloryStreakResponseToJson(
  GloryStreakResponse instance,
) => <String, dynamic>{
  'lastActivityDay': instance.lastActivityDay?.toIso8601String(),
  'voteStreakDays': instance.voteStreakDays,
  'predictionStreak': instance.predictionStreak,
};
