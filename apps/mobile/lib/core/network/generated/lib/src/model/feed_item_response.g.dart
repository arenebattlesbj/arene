// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_item_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$FeedItemResponseCWProxy {
  FeedItemResponse id(String id);

  FeedItemResponse type(FeedItemResponseTypeEnum type);

  FeedItemResponse createdAt(DateTime createdAt);

  FeedItemResponse content(Map<String, Object> content);

  FeedItemResponse sponsored(bool sponsored);

  FeedItemResponse sponsorBrandName(String? sponsorBrandName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `FeedItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// FeedItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  FeedItemResponse call({
    String id,
    FeedItemResponseTypeEnum type,
    DateTime createdAt,
    Map<String, Object> content,
    bool sponsored,
    String? sponsorBrandName,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfFeedItemResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfFeedItemResponse.copyWith.fieldName(...)`
class _$FeedItemResponseCWProxyImpl implements _$FeedItemResponseCWProxy {
  const _$FeedItemResponseCWProxyImpl(this._value);

  final FeedItemResponse _value;

  @override
  FeedItemResponse id(String id) => this(id: id);

  @override
  FeedItemResponse type(FeedItemResponseTypeEnum type) => this(type: type);

  @override
  FeedItemResponse createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  FeedItemResponse content(Map<String, Object> content) =>
      this(content: content);

  @override
  FeedItemResponse sponsored(bool sponsored) => this(sponsored: sponsored);

  @override
  FeedItemResponse sponsorBrandName(String? sponsorBrandName) =>
      this(sponsorBrandName: sponsorBrandName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `FeedItemResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// FeedItemResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  FeedItemResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? content = const $CopyWithPlaceholder(),
    Object? sponsored = const $CopyWithPlaceholder(),
    Object? sponsorBrandName = const $CopyWithPlaceholder(),
  }) {
    return FeedItemResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as FeedItemResponseTypeEnum,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      content: content == const $CopyWithPlaceholder()
          ? _value.content
          // ignore: cast_nullable_to_non_nullable
          : content as Map<String, Object>,
      sponsored: sponsored == const $CopyWithPlaceholder()
          ? _value.sponsored
          // ignore: cast_nullable_to_non_nullable
          : sponsored as bool,
      sponsorBrandName: sponsorBrandName == const $CopyWithPlaceholder()
          ? _value.sponsorBrandName
          // ignore: cast_nullable_to_non_nullable
          : sponsorBrandName as String?,
    );
  }
}

extension $FeedItemResponseCopyWith on FeedItemResponse {
  /// Returns a callable class that can be used as follows: `instanceOfFeedItemResponse.copyWith(...)` or like so:`instanceOfFeedItemResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$FeedItemResponseCWProxy get copyWith => _$FeedItemResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedItemResponse _$FeedItemResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('FeedItemResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'type', 'createdAt', 'content', 'sponsored'],
  );
  final val = FeedItemResponse(
    id: $checkedConvert('id', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$FeedItemResponseTypeEnumEnumMap, v),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    content: $checkedConvert(
      'content',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
    sponsored: $checkedConvert('sponsored', (v) => v as bool),
    sponsorBrandName: $checkedConvert('sponsorBrandName', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$FeedItemResponseToJson(FeedItemResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$FeedItemResponseTypeEnumEnumMap[instance.type]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'content': instance.content,
      'sponsored': instance.sponsored,
      'sponsorBrandName': ?instance.sponsorBrandName,
    };

const _$FeedItemResponseTypeEnumEnumMap = {
  FeedItemResponseTypeEnum.duel: 'duel',
  FeedItemResponseTypeEnum.publication: 'publication',
  FeedItemResponseTypeEnum.live: 'live',
  FeedItemResponseTypeEnum.ceremony: 'ceremony',
};
