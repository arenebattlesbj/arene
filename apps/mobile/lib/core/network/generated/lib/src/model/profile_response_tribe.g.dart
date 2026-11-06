// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_response_tribe.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProfileResponseTribeCWProxy {
  ProfileResponseTribe name(String? name);

  ProfileResponseTribe memberCount(int? memberCount);

  ProfileResponseTribe isMember(bool? isMember);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileResponseTribe(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileResponseTribe(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileResponseTribe call({String? name, int? memberCount, bool? isMember});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfProfileResponseTribe.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfProfileResponseTribe.copyWith.fieldName(...)`
class _$ProfileResponseTribeCWProxyImpl
    implements _$ProfileResponseTribeCWProxy {
  const _$ProfileResponseTribeCWProxyImpl(this._value);

  final ProfileResponseTribe _value;

  @override
  ProfileResponseTribe name(String? name) => this(name: name);

  @override
  ProfileResponseTribe memberCount(int? memberCount) =>
      this(memberCount: memberCount);

  @override
  ProfileResponseTribe isMember(bool? isMember) => this(isMember: isMember);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileResponseTribe(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileResponseTribe(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileResponseTribe call({
    Object? name = const $CopyWithPlaceholder(),
    Object? memberCount = const $CopyWithPlaceholder(),
    Object? isMember = const $CopyWithPlaceholder(),
  }) {
    return ProfileResponseTribe(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      memberCount: memberCount == const $CopyWithPlaceholder()
          ? _value.memberCount
          // ignore: cast_nullable_to_non_nullable
          : memberCount as int?,
      isMember: isMember == const $CopyWithPlaceholder()
          ? _value.isMember
          // ignore: cast_nullable_to_non_nullable
          : isMember as bool?,
    );
  }
}

extension $ProfileResponseTribeCopyWith on ProfileResponseTribe {
  /// Returns a callable class that can be used as follows: `instanceOfProfileResponseTribe.copyWith(...)` or like so:`instanceOfProfileResponseTribe.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProfileResponseTribeCWProxy get copyWith =>
      _$ProfileResponseTribeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileResponseTribe _$ProfileResponseTribeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProfileResponseTribe', json, ($checkedConvert) {
  final val = ProfileResponseTribe(
    name: $checkedConvert('name', (v) => v as String?),
    memberCount: $checkedConvert('memberCount', (v) => (v as num?)?.toInt()),
    isMember: $checkedConvert('isMember', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$ProfileResponseTribeToJson(
  ProfileResponseTribe instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'memberCount': ?instance.memberCount,
  'isMember': ?instance.isMember,
};
