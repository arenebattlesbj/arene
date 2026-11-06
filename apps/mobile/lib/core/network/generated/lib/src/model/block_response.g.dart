// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BlockResponseCWProxy {
  BlockResponse userId(String userId);

  BlockResponse name(String name);

  BlockResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockResponse call({String userId, String name, DateTime createdAt});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBlockResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBlockResponse.copyWith.fieldName(...)`
class _$BlockResponseCWProxyImpl implements _$BlockResponseCWProxy {
  const _$BlockResponseCWProxyImpl(this._value);

  final BlockResponse _value;

  @override
  BlockResponse userId(String userId) => this(userId: userId);

  @override
  BlockResponse name(String name) => this(name: name);

  @override
  BlockResponse createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockResponse call({
    Object? userId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return BlockResponse(
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $BlockResponseCopyWith on BlockResponse {
  /// Returns a callable class that can be used as follows: `instanceOfBlockResponse.copyWith(...)` or like so:`instanceOfBlockResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BlockResponseCWProxy get copyWith => _$BlockResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockResponse _$BlockResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BlockResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['userId', 'name', 'createdAt']);
      final val = BlockResponse(
        userId: $checkedConvert('userId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BlockResponseToJson(BlockResponse instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'name': instance.name,
      'createdAt': instance.createdAt.toIso8601String(),
    };
