// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preference_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationPreferenceDtoCWProxy {
  NotificationPreferenceDto category(
    NotificationPreferenceDtoCategoryEnum category,
  );

  NotificationPreferenceDto pushEnabled(bool pushEnabled);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPreferenceDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPreferenceDto(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPreferenceDto call({
    NotificationPreferenceDtoCategoryEnum category,
    bool pushEnabled,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationPreferenceDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationPreferenceDto.copyWith.fieldName(...)`
class _$NotificationPreferenceDtoCWProxyImpl
    implements _$NotificationPreferenceDtoCWProxy {
  const _$NotificationPreferenceDtoCWProxyImpl(this._value);

  final NotificationPreferenceDto _value;

  @override
  NotificationPreferenceDto category(
    NotificationPreferenceDtoCategoryEnum category,
  ) => this(category: category);

  @override
  NotificationPreferenceDto pushEnabled(bool pushEnabled) =>
      this(pushEnabled: pushEnabled);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPreferenceDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPreferenceDto(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPreferenceDto call({
    Object? category = const $CopyWithPlaceholder(),
    Object? pushEnabled = const $CopyWithPlaceholder(),
  }) {
    return NotificationPreferenceDto(
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as NotificationPreferenceDtoCategoryEnum,
      pushEnabled: pushEnabled == const $CopyWithPlaceholder()
          ? _value.pushEnabled
          // ignore: cast_nullable_to_non_nullable
          : pushEnabled as bool,
    );
  }
}

extension $NotificationPreferenceDtoCopyWith on NotificationPreferenceDto {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationPreferenceDto.copyWith(...)` or like so:`instanceOfNotificationPreferenceDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationPreferenceDtoCWProxy get copyWith =>
      _$NotificationPreferenceDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPreferenceDto _$NotificationPreferenceDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationPreferenceDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['category', 'pushEnabled']);
  final val = NotificationPreferenceDto(
    category: $checkedConvert(
      'category',
      (v) => $enumDecode(_$NotificationPreferenceDtoCategoryEnumEnumMap, v),
    ),
    pushEnabled: $checkedConvert('pushEnabled', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$NotificationPreferenceDtoToJson(
  NotificationPreferenceDto instance,
) => <String, dynamic>{
  'category':
      _$NotificationPreferenceDtoCategoryEnumEnumMap[instance.category]!,
  'pushEnabled': instance.pushEnabled,
};

const _$NotificationPreferenceDtoCategoryEnumEnumMap = {
  NotificationPreferenceDtoCategoryEnum.duelVerdict: 'duel_verdict',
  NotificationPreferenceDtoCategoryEnum.decisiveVote: 'decisive_vote',
  NotificationPreferenceDtoCategoryEnum.badge: 'badge',
  NotificationPreferenceDtoCategoryEnum.challenge: 'challenge',
  NotificationPreferenceDtoCategoryEnum.follow: 'follow',
  NotificationPreferenceDtoCategoryEnum.comment: 'comment',
  NotificationPreferenceDtoCategoryEnum.live: 'live',
  NotificationPreferenceDtoCategoryEnum.moderation: 'moderation',
};
