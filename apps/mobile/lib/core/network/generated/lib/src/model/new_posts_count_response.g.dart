// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'new_posts_count_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NewPostsCountResponseCWProxy {
  NewPostsCountResponse count(int count);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NewPostsCountResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NewPostsCountResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NewPostsCountResponse call({int count});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNewPostsCountResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNewPostsCountResponse.copyWith.fieldName(...)`
class _$NewPostsCountResponseCWProxyImpl
    implements _$NewPostsCountResponseCWProxy {
  const _$NewPostsCountResponseCWProxyImpl(this._value);

  final NewPostsCountResponse _value;

  @override
  NewPostsCountResponse count(int count) => this(count: count);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NewPostsCountResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NewPostsCountResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  NewPostsCountResponse call({Object? count = const $CopyWithPlaceholder()}) {
    return NewPostsCountResponse(
      count: count == const $CopyWithPlaceholder()
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
    );
  }
}

extension $NewPostsCountResponseCopyWith on NewPostsCountResponse {
  /// Returns a callable class that can be used as follows: `instanceOfNewPostsCountResponse.copyWith(...)` or like so:`instanceOfNewPostsCountResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NewPostsCountResponseCWProxy get copyWith =>
      _$NewPostsCountResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NewPostsCountResponse _$NewPostsCountResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NewPostsCountResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count']);
  final val = NewPostsCountResponse(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$NewPostsCountResponseToJson(
  NewPostsCountResponse instance,
) => <String, dynamic>{'count': instance.count};
