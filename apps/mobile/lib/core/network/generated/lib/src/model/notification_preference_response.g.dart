// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preference_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationPreferenceResponseCWProxy {
  NotificationPreferenceResponse category(
    NotificationPreferenceResponseCategoryEnum category,
  );

  NotificationPreferenceResponse pushEnabled(bool pushEnabled);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPreferenceResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPreferenceResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPreferenceResponse call({
    NotificationPreferenceResponseCategoryEnum category,
    bool pushEnabled,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationPreferenceResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationPreferenceResponse.copyWith.fieldName(...)`
class _$NotificationPreferenceResponseCWProxyImpl
    implements _$NotificationPreferenceResponseCWProxy {
  const _$NotificationPreferenceResponseCWProxyImpl(this._value);

  final NotificationPreferenceResponse _value;

  @override
  NotificationPreferenceResponse category(
    NotificationPreferenceResponseCategoryEnum category,
  ) => this(category: category);

  @override
  NotificationPreferenceResponse pushEnabled(bool pushEnabled) =>
      this(pushEnabled: pushEnabled);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPreferenceResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPreferenceResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPreferenceResponse call({
    Object? category = const $CopyWithPlaceholder(),
    Object? pushEnabled = const $CopyWithPlaceholder(),
  }) {
    return NotificationPreferenceResponse(
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as NotificationPreferenceResponseCategoryEnum,
      pushEnabled: pushEnabled == const $CopyWithPlaceholder()
          ? _value.pushEnabled
          // ignore: cast_nullable_to_non_nullable
          : pushEnabled as bool,
    );
  }
}

extension $NotificationPreferenceResponseCopyWith
    on NotificationPreferenceResponse {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationPreferenceResponse.copyWith(...)` or like so:`instanceOfNotificationPreferenceResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationPreferenceResponseCWProxy get copyWith =>
      _$NotificationPreferenceResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPreferenceResponse _$NotificationPreferenceResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationPreferenceResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['category', 'pushEnabled']);
  final val = NotificationPreferenceResponse(
    category: $checkedConvert(
      'category',
      (v) =>
          $enumDecode(_$NotificationPreferenceResponseCategoryEnumEnumMap, v),
    ),
    pushEnabled: $checkedConvert('pushEnabled', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$NotificationPreferenceResponseToJson(
  NotificationPreferenceResponse instance,
) => <String, dynamic>{
  'category':
      _$NotificationPreferenceResponseCategoryEnumEnumMap[instance.category]!,
  'pushEnabled': instance.pushEnabled,
};

const _$NotificationPreferenceResponseCategoryEnumEnumMap = {
  NotificationPreferenceResponseCategoryEnum.duelVerdict: 'duel_verdict',
  NotificationPreferenceResponseCategoryEnum.decisiveVote: 'decisive_vote',
  NotificationPreferenceResponseCategoryEnum.badge: 'badge',
  NotificationPreferenceResponseCategoryEnum.challenge: 'challenge',
  NotificationPreferenceResponseCategoryEnum.follow: 'follow',
  NotificationPreferenceResponseCategoryEnum.comment: 'comment',
  NotificationPreferenceResponseCategoryEnum.live: 'live',
  NotificationPreferenceResponseCategoryEnum.moderation: 'moderation',
};
