// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationResponseCWProxy {
  NotificationResponse id(String id);

  NotificationResponse category(NotificationResponseCategoryEnum category);

  NotificationResponse title(String title);

  NotificationResponse body(String body);

  NotificationResponse routeType(String routeType);

  NotificationResponse routeId(String routeId);

  NotificationResponse createdAt(DateTime createdAt);

  NotificationResponse readAt(DateTime? readAt);

  NotificationResponse sourceUserName(String? sourceUserName);

  NotificationResponse sourceAvatarUrl(String? sourceAvatarUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationResponse call({
    String id,
    NotificationResponseCategoryEnum category,
    String title,
    String body,
    String routeType,
    String routeId,
    DateTime createdAt,
    DateTime? readAt,
    String? sourceUserName,
    String? sourceAvatarUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationResponse.copyWith.fieldName(...)`
class _$NotificationResponseCWProxyImpl
    implements _$NotificationResponseCWProxy {
  const _$NotificationResponseCWProxyImpl(this._value);

  final NotificationResponse _value;

  @override
  NotificationResponse id(String id) => this(id: id);

  @override
  NotificationResponse category(NotificationResponseCategoryEnum category) =>
      this(category: category);

  @override
  NotificationResponse title(String title) => this(title: title);

  @override
  NotificationResponse body(String body) => this(body: body);

  @override
  NotificationResponse routeType(String routeType) =>
      this(routeType: routeType);

  @override
  NotificationResponse routeId(String routeId) => this(routeId: routeId);

  @override
  NotificationResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  NotificationResponse readAt(DateTime? readAt) => this(readAt: readAt);

  @override
  NotificationResponse sourceUserName(String? sourceUserName) =>
      this(sourceUserName: sourceUserName);

  @override
  NotificationResponse sourceAvatarUrl(String? sourceAvatarUrl) =>
      this(sourceAvatarUrl: sourceAvatarUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? routeType = const $CopyWithPlaceholder(),
    Object? routeId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? readAt = const $CopyWithPlaceholder(),
    Object? sourceUserName = const $CopyWithPlaceholder(),
    Object? sourceAvatarUrl = const $CopyWithPlaceholder(),
  }) {
    return NotificationResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as NotificationResponseCategoryEnum,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      body: body == const $CopyWithPlaceholder()
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String,
      routeType: routeType == const $CopyWithPlaceholder()
          ? _value.routeType
          // ignore: cast_nullable_to_non_nullable
          : routeType as String,
      routeId: routeId == const $CopyWithPlaceholder()
          ? _value.routeId
          // ignore: cast_nullable_to_non_nullable
          : routeId as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      readAt: readAt == const $CopyWithPlaceholder()
          ? _value.readAt
          // ignore: cast_nullable_to_non_nullable
          : readAt as DateTime?,
      sourceUserName: sourceUserName == const $CopyWithPlaceholder()
          ? _value.sourceUserName
          // ignore: cast_nullable_to_non_nullable
          : sourceUserName as String?,
      sourceAvatarUrl: sourceAvatarUrl == const $CopyWithPlaceholder()
          ? _value.sourceAvatarUrl
          // ignore: cast_nullable_to_non_nullable
          : sourceAvatarUrl as String?,
    );
  }
}

extension $NotificationResponseCopyWith on NotificationResponse {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationResponse.copyWith(...)` or like so:`instanceOfNotificationResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationResponseCWProxy get copyWith =>
      _$NotificationResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationResponse _$NotificationResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'category',
      'title',
      'body',
      'routeType',
      'routeId',
      'createdAt',
      'readAt',
      'sourceUserName',
      'sourceAvatarUrl',
    ],
  );
  final val = NotificationResponse(
    id: $checkedConvert('id', (v) => v as String),
    category: $checkedConvert(
      'category',
      (v) => $enumDecode(_$NotificationResponseCategoryEnumEnumMap, v),
    ),
    title: $checkedConvert('title', (v) => v as String),
    body: $checkedConvert('body', (v) => v as String),
    routeType: $checkedConvert('routeType', (v) => v as String),
    routeId: $checkedConvert('routeId', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    readAt: $checkedConvert(
      'readAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    sourceUserName: $checkedConvert('sourceUserName', (v) => v as String?),
    sourceAvatarUrl: $checkedConvert('sourceAvatarUrl', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$NotificationResponseToJson(
  NotificationResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'category': _$NotificationResponseCategoryEnumEnumMap[instance.category]!,
  'title': instance.title,
  'body': instance.body,
  'routeType': instance.routeType,
  'routeId': instance.routeId,
  'createdAt': instance.createdAt.toIso8601String(),
  'readAt': instance.readAt?.toIso8601String(),
  'sourceUserName': instance.sourceUserName,
  'sourceAvatarUrl': instance.sourceAvatarUrl,
};

const _$NotificationResponseCategoryEnumEnumMap = {
  NotificationResponseCategoryEnum.duelVerdict: 'duel_verdict',
  NotificationResponseCategoryEnum.decisiveVote: 'decisive_vote',
  NotificationResponseCategoryEnum.badge: 'badge',
  NotificationResponseCategoryEnum.challenge: 'challenge',
  NotificationResponseCategoryEnum.follow: 'follow',
  NotificationResponseCategoryEnum.comment: 'comment',
  NotificationResponseCategoryEnum.live: 'live',
  NotificationResponseCategoryEnum.moderation: 'moderation',
};
