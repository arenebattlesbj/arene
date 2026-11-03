// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation_queue_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ModerationQueueResponseCWProxy {
  ModerationQueueResponse items(List<ModerationQueueItemResponse> items);

  ModerationQueueResponse nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerationQueueResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerationQueueResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerationQueueResponse call({
    List<ModerationQueueItemResponse> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfModerationQueueResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfModerationQueueResponse.copyWith.fieldName(...)`
class _$ModerationQueueResponseCWProxyImpl
    implements _$ModerationQueueResponseCWProxy {
  const _$ModerationQueueResponseCWProxyImpl(this._value);

  final ModerationQueueResponse _value;

  @override
  ModerationQueueResponse items(List<ModerationQueueItemResponse> items) =>
      this(items: items);

  @override
  ModerationQueueResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ModerationQueueResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ModerationQueueResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ModerationQueueResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return ModerationQueueResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ModerationQueueItemResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $ModerationQueueResponseCopyWith on ModerationQueueResponse {
  /// Returns a callable class that can be used as follows: `instanceOfModerationQueueResponse.copyWith(...)` or like so:`instanceOfModerationQueueResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ModerationQueueResponseCWProxy get copyWith =>
      _$ModerationQueueResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ModerationQueueResponse _$ModerationQueueResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ModerationQueueResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = ModerationQueueResponse(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                ModerationQueueItemResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ModerationQueueResponseToJson(
  ModerationQueueResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': ?instance.nextCursor,
};
