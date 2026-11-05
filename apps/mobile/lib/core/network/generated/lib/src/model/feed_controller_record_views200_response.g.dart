// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_controller_record_views200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$FeedControllerRecordViews200ResponseCWProxy {
  FeedControllerRecordViews200Response recorded(int? recorded);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `FeedControllerRecordViews200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// FeedControllerRecordViews200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  FeedControllerRecordViews200Response call({int? recorded});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfFeedControllerRecordViews200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfFeedControllerRecordViews200Response.copyWith.fieldName(...)`
class _$FeedControllerRecordViews200ResponseCWProxyImpl
    implements _$FeedControllerRecordViews200ResponseCWProxy {
  const _$FeedControllerRecordViews200ResponseCWProxyImpl(this._value);

  final FeedControllerRecordViews200Response _value;

  @override
  FeedControllerRecordViews200Response recorded(int? recorded) =>
      this(recorded: recorded);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `FeedControllerRecordViews200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// FeedControllerRecordViews200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  FeedControllerRecordViews200Response call({
    Object? recorded = const $CopyWithPlaceholder(),
  }) {
    return FeedControllerRecordViews200Response(
      recorded: recorded == const $CopyWithPlaceholder()
          ? _value.recorded
          // ignore: cast_nullable_to_non_nullable
          : recorded as int?,
    );
  }
}

extension $FeedControllerRecordViews200ResponseCopyWith
    on FeedControllerRecordViews200Response {
  /// Returns a callable class that can be used as follows: `instanceOfFeedControllerRecordViews200Response.copyWith(...)` or like so:`instanceOfFeedControllerRecordViews200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$FeedControllerRecordViews200ResponseCWProxy get copyWith =>
      _$FeedControllerRecordViews200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedControllerRecordViews200Response
_$FeedControllerRecordViews200ResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FeedControllerRecordViews200Response', json, (
      $checkedConvert,
    ) {
      final val = FeedControllerRecordViews200Response(
        recorded: $checkedConvert('recorded', (v) => (v as num?)?.toInt()),
      );
      return val;
    });

Map<String, dynamic> _$FeedControllerRecordViews200ResponseToJson(
  FeedControllerRecordViews200Response instance,
) => <String, dynamic>{'recorded': ?instance.recorded};
