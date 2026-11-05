// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_connection_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProfileConnectionResponseCWProxy {
  ProfileConnectionResponse id(String id);

  ProfileConnectionResponse name(String name);

  ProfileConnectionResponse verified(bool verified);

  ProfileConnectionResponse avatarUrl(String? avatarUrl);

  ProfileConnectionResponse followers(int followers);

  ProfileConnectionResponse isFollowing(bool isFollowing);

  ProfileConnectionResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileConnectionResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileConnectionResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileConnectionResponse call({
    String id,
    String name,
    bool verified,
    String? avatarUrl,
    int followers,
    bool isFollowing,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfProfileConnectionResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfProfileConnectionResponse.copyWith.fieldName(...)`
class _$ProfileConnectionResponseCWProxyImpl
    implements _$ProfileConnectionResponseCWProxy {
  const _$ProfileConnectionResponseCWProxyImpl(this._value);

  final ProfileConnectionResponse _value;

  @override
  ProfileConnectionResponse id(String id) => this(id: id);

  @override
  ProfileConnectionResponse name(String name) => this(name: name);

  @override
  ProfileConnectionResponse verified(bool verified) => this(verified: verified);

  @override
  ProfileConnectionResponse avatarUrl(String? avatarUrl) =>
      this(avatarUrl: avatarUrl);

  @override
  ProfileConnectionResponse followers(int followers) =>
      this(followers: followers);

  @override
  ProfileConnectionResponse isFollowing(bool isFollowing) =>
      this(isFollowing: isFollowing);

  @override
  ProfileConnectionResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileConnectionResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileConnectionResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileConnectionResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? verified = const $CopyWithPlaceholder(),
    Object? avatarUrl = const $CopyWithPlaceholder(),
    Object? followers = const $CopyWithPlaceholder(),
    Object? isFollowing = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return ProfileConnectionResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      verified: verified == const $CopyWithPlaceholder()
          ? _value.verified
          // ignore: cast_nullable_to_non_nullable
          : verified as bool,
      avatarUrl: avatarUrl == const $CopyWithPlaceholder()
          ? _value.avatarUrl
          // ignore: cast_nullable_to_non_nullable
          : avatarUrl as String?,
      followers: followers == const $CopyWithPlaceholder()
          ? _value.followers
          // ignore: cast_nullable_to_non_nullable
          : followers as int,
      isFollowing: isFollowing == const $CopyWithPlaceholder()
          ? _value.isFollowing
          // ignore: cast_nullable_to_non_nullable
          : isFollowing as bool,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $ProfileConnectionResponseCopyWith on ProfileConnectionResponse {
  /// Returns a callable class that can be used as follows: `instanceOfProfileConnectionResponse.copyWith(...)` or like so:`instanceOfProfileConnectionResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProfileConnectionResponseCWProxy get copyWith =>
      _$ProfileConnectionResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileConnectionResponse _$ProfileConnectionResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProfileConnectionResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'verified',
      'avatarUrl',
      'followers',
      'isFollowing',
      'createdAt',
    ],
  );
  final val = ProfileConnectionResponse(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    verified: $checkedConvert('verified', (v) => v as bool),
    avatarUrl: $checkedConvert('avatarUrl', (v) => v as String?),
    followers: $checkedConvert('followers', (v) => (v as num).toInt()),
    isFollowing: $checkedConvert('isFollowing', (v) => v as bool),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$ProfileConnectionResponseToJson(
  ProfileConnectionResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'verified': instance.verified,
  'avatarUrl': instance.avatarUrl,
  'followers': instance.followers,
  'isFollowing': instance.isFollowing,
  'createdAt': instance.createdAt.toIso8601String(),
};
