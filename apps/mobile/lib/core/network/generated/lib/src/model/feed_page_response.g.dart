// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$FeedPageResponseCWProxy {
  FeedPageResponse items(List<FeedItemResponse> items);

  FeedPageResponse nextCursor(String? nextCursor);

  FeedPageResponse remainingDuelsToVote(int? remainingDuelsToVote);

  FeedPageResponse verdictsAvailable(bool? verdictsAvailable);

  FeedPageResponse trendingCreators(List<Object>? trendingCreators);

  FeedPageResponse trendingHashtags(List<Object>? trendingHashtags);

  FeedPageResponse suggestedCreators(List<Object>? suggestedCreators);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `FeedPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// FeedPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  FeedPageResponse call({
    List<FeedItemResponse> items,
    String? nextCursor,
    int? remainingDuelsToVote,
    bool? verdictsAvailable,
    List<Object>? trendingCreators,
    List<Object>? trendingHashtags,
    List<Object>? suggestedCreators,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfFeedPageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfFeedPageResponse.copyWith.fieldName(...)`
class _$FeedPageResponseCWProxyImpl implements _$FeedPageResponseCWProxy {
  const _$FeedPageResponseCWProxyImpl(this._value);

  final FeedPageResponse _value;

  @override
  FeedPageResponse items(List<FeedItemResponse> items) => this(items: items);

  @override
  FeedPageResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  FeedPageResponse remainingDuelsToVote(int? remainingDuelsToVote) =>
      this(remainingDuelsToVote: remainingDuelsToVote);

  @override
  FeedPageResponse verdictsAvailable(bool? verdictsAvailable) =>
      this(verdictsAvailable: verdictsAvailable);

  @override
  FeedPageResponse trendingCreators(List<Object>? trendingCreators) =>
      this(trendingCreators: trendingCreators);

  @override
  FeedPageResponse trendingHashtags(List<Object>? trendingHashtags) =>
      this(trendingHashtags: trendingHashtags);

  @override
  FeedPageResponse suggestedCreators(List<Object>? suggestedCreators) =>
      this(suggestedCreators: suggestedCreators);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `FeedPageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// FeedPageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  FeedPageResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? remainingDuelsToVote = const $CopyWithPlaceholder(),
    Object? verdictsAvailable = const $CopyWithPlaceholder(),
    Object? trendingCreators = const $CopyWithPlaceholder(),
    Object? trendingHashtags = const $CopyWithPlaceholder(),
    Object? suggestedCreators = const $CopyWithPlaceholder(),
  }) {
    return FeedPageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<FeedItemResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      remainingDuelsToVote: remainingDuelsToVote == const $CopyWithPlaceholder()
          ? _value.remainingDuelsToVote
          // ignore: cast_nullable_to_non_nullable
          : remainingDuelsToVote as int?,
      verdictsAvailable: verdictsAvailable == const $CopyWithPlaceholder()
          ? _value.verdictsAvailable
          // ignore: cast_nullable_to_non_nullable
          : verdictsAvailable as bool?,
      trendingCreators: trendingCreators == const $CopyWithPlaceholder()
          ? _value.trendingCreators
          // ignore: cast_nullable_to_non_nullable
          : trendingCreators as List<Object>?,
      trendingHashtags: trendingHashtags == const $CopyWithPlaceholder()
          ? _value.trendingHashtags
          // ignore: cast_nullable_to_non_nullable
          : trendingHashtags as List<Object>?,
      suggestedCreators: suggestedCreators == const $CopyWithPlaceholder()
          ? _value.suggestedCreators
          // ignore: cast_nullable_to_non_nullable
          : suggestedCreators as List<Object>?,
    );
  }
}

extension $FeedPageResponseCopyWith on FeedPageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfFeedPageResponse.copyWith(...)` or like so:`instanceOfFeedPageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$FeedPageResponseCWProxy get copyWith => _$FeedPageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedPageResponse _$FeedPageResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FeedPageResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = FeedPageResponse(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => FeedItemResponse.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
        remainingDuelsToVote: $checkedConvert(
          'remainingDuelsToVote',
          (v) => (v as num?)?.toInt(),
        ),
        verdictsAvailable: $checkedConvert(
          'verdictsAvailable',
          (v) => v as bool?,
        ),
        trendingCreators: $checkedConvert(
          'trendingCreators',
          (v) => (v as List<dynamic>?)?.map((e) => e as Object).toList(),
        ),
        trendingHashtags: $checkedConvert(
          'trendingHashtags',
          (v) => (v as List<dynamic>?)?.map((e) => e as Object).toList(),
        ),
        suggestedCreators: $checkedConvert(
          'suggestedCreators',
          (v) => (v as List<dynamic>?)?.map((e) => e as Object).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$FeedPageResponseToJson(FeedPageResponse instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': ?instance.nextCursor,
      'remainingDuelsToVote': ?instance.remainingDuelsToVote,
      'verdictsAvailable': ?instance.verdictsAvailable,
      'trendingCreators': ?instance.trendingCreators,
      'trendingHashtags': ?instance.trendingHashtags,
      'suggestedCreators': ?instance.suggestedCreators,
    };
